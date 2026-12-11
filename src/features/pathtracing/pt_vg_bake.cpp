#include "stdafx.h"
#include "common.hpp"
#include "pt_vg.hpp"

#include <array>
#include <cmath>
#include <cstring>
#include <fstream>

// The virtual geometry bake (pt_vg.hpp): a relief mesh welded, its edges told smooth or seam, its larger triangles split
// into patches by conforming longest-edge bisection (Rivara), and the patches grouped into sections. Every point a patch
// has is named by where it lies on the mesh (a corner, a place along an edge between two corners, a place inside a
// triangle), at barycentrics that are exact binary fractions, so the triangles on both sides of a smooth edge split it at
// the same points and the GPU works them out alike (vg.hlsl).

namespace
{
    using namespace pt::vg;

    constexpr uint32_t None = UINT32_MAX;
    constexpr uint32_t MaxPatches = 4u << 20;   // of one mesh: past it the bake stops splitting

    uint32_t Bits(float f)
    {
        uint32_t b;
        std::memcpy(&b, &f, sizeof(b));
        return b;
    }

    struct V3
    {
        float x = 0, y = 0, z = 0;
    };
    V3 operator+(V3 a, V3 b) { return { a.x + b.x, a.y + b.y, a.z + b.z }; }
    V3 operator-(V3 a, V3 b) { return { a.x - b.x, a.y - b.y, a.z - b.z }; }
    V3 operator*(V3 a, float s) { return { a.x * s, a.y * s, a.z * s }; }
    float Dot(V3 a, V3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
    V3 Cross(V3 a, V3 b) { return { a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x }; }
    float Length(V3 a) { return std::sqrt(Dot(a, a)); }

    struct Hasher
    {
        uint64_t h = 1469598103934665603ull;
        void Bytes(const void* data, size_t size)
        {
            const auto* p = static_cast<const uint8_t*>(data);
            for (size_t i = 0; i < size; ++i)
            {
                h ^= p[i];
                h *= 1099511628211ull;
            }
        }
        template <typename T>
        void Value(const T& v) { Bytes(&v, sizeof(v)); }
    };

    template <size_t N>
    struct ArrayHash
    {
        size_t operator()(const std::array<uint32_t, N>& a) const
        {
            uint64_t h = 1469598103934665603ull;
            for (uint32_t v : a)
            {
                h ^= v;
                h *= 1099511628211ull;
                h ^= h >> 29;
            }
            return static_cast<size_t>(h ^ (h >> 32));
        }
    };

    uint64_t PairKey(uint32_t a, uint32_t b)
    {
        return a < b ? (static_cast<uint64_t>(a) << 32) | b : (static_cast<uint64_t>(b) << 32) | a;
    }

    // A triangle of the refinement
    struct Work
    {
        uint32_t parent;
        uint32_t pt[3];
        float    b[3][2];
        bool     alive;
    };

    class Baker
    {
    public:
        Baker(const Source& s, const BakeSettings& settings) : s(s), settings(settings) {}

        std::shared_ptr<Mesh> Run(uint64_t hash)
        {
            mesh = std::make_shared<Mesh>();
            mesh->hash = hash;
            mesh->scale = s.scale;
            mesh->floorHeight = s.floorHeight;
            uint32_t top = 0;
            while ((1u << top) < std::max(s.mapWidth, s.mapHeight))
                ++top;
            mesh->topMip = top;
            const uint32_t triangles = static_cast<uint32_t>(s.indices.size() / 3);
            mesh->baseTriangles = triangles;
            Weld(triangles);
            Classify(triangles);
            Lines(triangles);
            Refine(triangles);
            Collect();
            Group();
            PlaceTrims();
            return mesh;
        }

    private:
        const Source& s;
        const BakeSettings& settings;
        std::shared_ptr<Mesh> mesh;

        // Per base triangle
        std::vector<std::array<uint32_t, 3>> corners;   // welded Corner ids
        std::vector<uint8_t> flat;
        std::vector<uint8_t> smooth;                    // bit e: edge e is smooth (shared, same corners, not a seam)
        std::vector<uint8_t> bulge;                     // bit e: edge e bulges (PN)
        std::vector<uint32_t> trimStart;                // into mesh->trims (words), None: no lines
        std::vector<uint8_t> bridge;                    // bit e: outside corner edge e closed by a bridge to the other face
        std::vector<uint8_t> rim;                       // bit e: a rounded open edge (an outside corner with another mesh, or an
                                                        // edge with no face beside it in this mesh): its curtain from the edge

        // Points
        std::unordered_map<std::array<uint32_t, 4>, uint32_t, ArrayHash<4>> pointIds;
        std::vector<V3> pointPos;
        std::vector<std::array<float, 2>> pointUv;

        std::vector<Work> work;
        std::unordered_map<uint64_t, std::array<uint32_t, 2>> adjacent;   // point pair -> the triangles on it

        V3 CornerPos(uint32_t c) const { return { mesh->corners[c].position[0], mesh->corners[c].position[1], mesh->corners[c].position[2] }; }

        void Weld(uint32_t triangles)
        {
            std::unordered_map<std::array<uint32_t, 8>, uint32_t, ArrayHash<8>> ids;
            corners.resize(triangles);
            const auto vertex = [&](uint32_t i) { return &s.vertices[static_cast<size_t>(i) * 8]; };
            const uint32_t vertexCount = static_cast<uint32_t>(s.vertices.size() / 8);
            for (uint32_t t = 0; t < triangles; ++t)
            {
                uint32_t idx[3];
                for (int k = 0; k < 3; ++k)
                    idx[k] = std::min(s.indices[t * 3 + k], vertexCount ? vertexCount - 1 : 0);
                const float* v0 = vertex(idx[0]);
                const float* v1 = vertex(idx[1]);
                const float* v2 = vertex(idx[2]);
                // Without a vertex normal the face's, as displace.hlsl TriangleCorner has it, to a 16384th: faces in one
                // plane share theirs
                const V3 p0{ v0[0], v0[1], v0[2] }, p1{ v1[0], v1[1], v1[2] }, p2{ v2[0], v2[1], v2[2] };
                V3 face = Cross(p2 - p0, p1 - p0);
                const float len = Length(face);
                face = len > 1e-10f ? face * (1.0f / len) : V3{};
                face = { std::round(face.x * 16384.0f) / 16384.0f, std::round(face.y * 16384.0f) / 16384.0f,
                         std::round(face.z * 16384.0f) / 16384.0f };
                for (int k = 0; k < 3; ++k)
                {
                    const float* v = vertex(idx[k]);
                    Corner c{};
                    std::memcpy(c.position, v, 12);
                    std::memcpy(c.normal, v + 3, 12);
                    if (c.normal[0] * c.normal[0] + c.normal[1] * c.normal[1] + c.normal[2] * c.normal[2] < 1e-6f)
                    {
                        c.normal[0] = face.x;
                        c.normal[1] = face.y;
                        c.normal[2] = face.z;
                    }
                    c.uv[0] = v[6] * s.rowU[0] + v[7] * s.rowU[1] + s.rowU[3];
                    c.uv[1] = v[6] * s.rowV[0] + v[7] * s.rowV[1] + s.rowV[3];
                    std::array<uint32_t, 8> key{};
                    for (int i = 0; i < 3; ++i)
                        key[i] = Bits(c.position[i]);
                    for (int i = 0; i < 3; ++i)
                        key[3 + i] = Bits(c.normal[i]);
                    key[6] = Bits(c.uv[0]);
                    key[7] = Bits(c.uv[1]);
                    const auto [it, added] = ids.try_emplace(key, static_cast<uint32_t>(mesh->corners.size()));
                    if (added)
                        mesh->corners.push_back(c);
                    corners[t][k] = it->second;
                }
            }
        }

        bool Degenerate(uint32_t t) const
        {
            const Corner& a = mesh->corners[corners[t][0]];
            const Corner& b = mesh->corners[corners[t][1]];
            const Corner& c = mesh->corners[corners[t][2]];
            const V3 e1 = CornerPos(corners[t][1]) - CornerPos(corners[t][0]);
            const V3 e2 = CornerPos(corners[t][2]) - CornerPos(corners[t][0]);
            const float area = Length(Cross(e1, e2));
            const float du1 = (b.uv[0] - a.uv[0]) * s.mapWidth, dv1 = (b.uv[1] - a.uv[1]) * s.mapHeight;
            const float du2 = (c.uv[0] - a.uv[0]) * s.mapWidth, dv2 = (c.uv[1] - a.uv[1]) * s.mapHeight;
            const float det = du1 * dv2 - du2 * dv1;
            return !(area > 1e-12f) || !(std::fabs(det) > 1e-12f) || !std::isfinite(det);
        }

        void Classify(uint32_t triangles)
        {
            flat.assign(triangles, 0);
            smooth.assign(triangles, 0);
            bulge.assign(triangles, 0);
            for (uint32_t t = 0; t < triangles; ++t)
            {
                const uint32_t seams = t < s.seams.size() ? s.seams[t] : 7u;
                flat[t] = (seams & ReliefFlat) != 0 || Degenerate(t) || s.scale <= 0.0f;
            }
            // An edge is smooth where exactly one other triangle has the same two corners (welded: the same position,
            // normal and texture coordinates), neither marks it a seam and neither is flat
            std::unordered_map<uint64_t, std::vector<std::pair<uint32_t, uint32_t>>> edges;
            for (uint32_t t = 0; t < triangles; ++t)
                for (uint32_t e = 0; e < 3; ++e)
                    edges[PairKey(corners[t][e], corners[t][(e + 1) % 3])].push_back({ t, e });
            const float cosLimit = std::cos(settings.smoothAngle * 3.14159265f / 180.0f);
            // A corner's normal close to its face's (within 0.6 of the angle: 30 degrees): a facet of a curved surface.
            // A box whose vertex normals are averaged over its sides (45 degrees and more off each face) stays flat
            const float cosFace = std::cos(0.6f * settings.smoothAngle * 3.14159265f / 180.0f);
            const auto nearFace = [&](uint32_t t, const V3& n)
            {
                V3 face = Cross(CornerPos(corners[t][2]) - CornerPos(corners[t][0]), CornerPos(corners[t][1]) - CornerPos(corners[t][0]));
                const float lf = Length(face), ln = Length(n);
                if (lf < 1e-12f || ln < 1e-6f)
                    return false;
                // The face's side the vertex normals lie on (its winding is not known)
                const Corner& c0 = mesh->corners[corners[t][0]];
                const Corner& c1 = mesh->corners[corners[t][1]];
                const Corner& c2 = mesh->corners[corners[t][2]];
                const V3 sum{ c0.normal[0] + c1.normal[0] + c2.normal[0], c0.normal[1] + c1.normal[1] + c2.normal[1],
                              c0.normal[2] + c1.normal[2] + c2.normal[2] };
                if (Dot(face, sum) < 0.0f)
                    face = face * -1.0f;
                return Dot(face, n) / (lf * ln) >= cosFace;
            };
            for (const auto& [key, sides] : edges)
            {
                if (sides.size() != 2)
                    continue;
                const auto [t0, e0] = sides[0];
                const auto [t1, e1] = sides[1];
                const uint32_t s0 = t0 < s.seams.size() ? s.seams[t0] : 7u, s1 = t1 < s.seams.size() ? s.seams[t1] : 7u;
                if (t0 == t1 || flat[t0] || flat[t1] || (s0 & (1u << e0)) || (s1 & (1u << e1)))
                    continue;
                smooth[t0] |= 1u << e0;
                smooth[t1] |= 1u << e1;
                // Bulging (PN) where the two corners' normals turn by less than the angle: a box whose corners share
                // one normal stays a box
                const Corner& a = mesh->corners[corners[t0][e0]];
                const Corner& b = mesh->corners[corners[t0][(e0 + 1) % 3]];
                const V3 na{ a.normal[0], a.normal[1], a.normal[2] }, nb{ b.normal[0], b.normal[1], b.normal[2] };
                const float la = Length(na), lb = Length(nb);
                if (settings.smooth && la > 1e-6f && lb > 1e-6f && Dot(na, nb) / (la * lb) >= cosLimit &&
                    nearFace(t0, na) && nearFace(t0, nb) && nearFace(t1, na) && nearFace(t1, nb))
                {
                    bulge[t0] |= 1u << e0;
                    bulge[t1] |= 1u << e1;
                }
            }
        }

        // The triangle's vertex normals at its edge e's ends lean off its face (normals rounded over the corner): moved along
        // them, the two faces of an outside corner move apart by the difference of their heights, a slit along the corner;
        // with the face's own normals they cross and close by themselves
        bool Rounded(uint32_t t, uint32_t e) const
        {
            const auto pos = [&](uint32_t k) { const Corner& c = mesh->corners[corners[t][k]]; return V3{ c.position[0], c.position[1], c.position[2] }; };
            const V3 face = Cross(pos(1) - pos(0), pos(2) - pos(0));
            const float fl = Length(face);
            if (!(fl > 0.0f))
                return false;
            for (const uint32_t k : { e, (e + 1) % 3 })
            {
                const Corner& c = mesh->corners[corners[t][k]];
                const V3 n{ c.normal[0], c.normal[1], c.normal[2] };
                const float nl = Length(n);
                if (nl > 0.0f && std::fabs(Dot(n, face)) < 0.999f * nl * fl)
                    return true;
            }
            return false;
        }

        // The outside corners with another face of this mesh (ReliefConvex: displace.hlsl ClassifyCS): per such edge its
        // ends as both faces' corners, for the triangle's own and for every triangle on either end's corner (its smooth
        // neighbours there take the same points back, vg.hlsl Trim). An outside corner with another mesh (LinkCS) has no
        // face here to trim by: counted for the log.
        void Lines(uint32_t triangles)
        {
            trimStart.assign(triangles, None);
            const auto posKey = [&](uint32_t a, uint32_t b)
            {
                std::array<uint32_t, 6> key{};
                const Corner& x = mesh->corners[a];
                const Corner& y = mesh->corners[b];
                const bool swap = std::memcmp(x.position, y.position, 12) > 0;
                const Corner& lo = swap ? y : x;
                const Corner& hi = swap ? x : y;
                for (int i = 0; i < 3; ++i)
                {
                    key[i] = Bits(lo.position[i]);
                    key[3 + i] = Bits(hi.position[i]);
                }
                return key;
            };
            std::unordered_map<std::array<uint32_t, 6>, std::vector<std::pair<uint32_t, uint32_t>>, ArrayHash<6>> byPosition;
            for (uint32_t t = 0; t < triangles; ++t)
                if (!flat[t])
                    for (uint32_t e = 0; e < 3; ++e)
                        byPosition[posKey(corners[t][e], corners[t][(e + 1) % 3])].push_back({ t, e });
            std::vector<std::vector<TrimLine>> lines(triangles);
            std::vector<TrimLine> all;
            uint32_t missed = 0, bridges = 0, rims = 0;
            bridge.assign(triangles, 0);
            rim.assign(triangles, 0);
            for (uint32_t t = 0; t < triangles; ++t)
            {
                const uint32_t seams = t < s.seams.size() ? s.seams[t] : 0u;
                if (flat[t] || (seams & (7u * ReliefConvex)) == 0)
                    continue;
                for (uint32_t e = 0; e < 3; ++e)
                {
                    if ((seams & (ReliefConvex << e)) == 0)
                        continue;
                    const uint32_t a = corners[t][e], b = corners[t][(e + 1) % 3];
                    const Corner& ca = mesh->corners[a];
                    bool found = false;
                    for (const auto& [o, oe] : byPosition[posKey(a, b)])
                    {
                        if (o == t)
                            continue;
                        const uint32_t oa = corners[o][oe], ob = corners[o][(oe + 1) % 3];
                        if (oa == a || oa == b || ob == a || ob == b)
                            continue;   // the same corners: smooth, not a corner
                        const bool same = std::memcmp(mesh->corners[oa].position, ca.position, 12) == 0;
                        const TrimLine line{ a, b, same ? oa : ob, same ? ob : oa };
                        lines[t].push_back(line);
                        all.push_back(line);
                        found = true;
                        if (Rounded(t, e) || Rounded(o, oe))
                        {
                            bridge[t] |= static_cast<uint8_t>(1u << e);
                            ++bridges;
                        }
                        break;
                    }
                    missed += found ? 0u : 1u;
                    if (!found && Rounded(t, e))
                    {
                        rim[t] |= static_cast<uint8_t>(1u << e);
                        ++rims;
                    }
                }
            }
            // Open edges (a seam with no face of this mesh along it, not continued by another mesh's same surface): the mesh
            // is open there (the game's other mesh beside it hides its inside), and the relief carved in from the edge would
            // open its inside to the view: a curtain from the edge down to the floor closes it, as the box relief's cut face
            uint32_t openRims = 0;
            for (uint32_t t = 0; t < triangles; ++t)
            {
                const uint32_t seams = t < s.seams.size() ? s.seams[t] : 0u;
                if (flat[t])
                    continue;
                for (uint32_t e = 0; e < 3; ++e)
                {
                    const uint32_t kinds = (ReliefConvex | ReliefConcave | ReliefContinued) << e;
                    if ((smooth[t] & (1u << e)) || !(seams & (1u << e)) || (seams & kinds))
                        continue;
                    const auto& along = byPosition[posKey(corners[t][e], corners[t][(e + 1) % 3])];
                    if (std::any_of(along.begin(), along.end(), [&](const auto& other) { return other.first != t; }))
                        continue;
                    rim[t] |= static_cast<uint8_t>(1u << e);
                    ++openRims;
                }
            }

            // The lines through a triangle's corners, after its own
            std::unordered_map<uint32_t, std::vector<uint32_t>> cornerTriangles;
            if (!all.empty())
                for (uint32_t t = 0; t < triangles; ++t)
                    if (!flat[t])
                        for (uint32_t k = 0; k < 3; ++k)
                            cornerTriangles[corners[t][k]].push_back(t);
            for (const TrimLine& line : all)
                for (const uint32_t end : { line.a, line.b })
                {
                    const auto it = cornerTriangles.find(end);
                    if (it == cornerTriangles.end())
                        continue;
                    for (const uint32_t t : it->second)
                    {
                        auto& list = lines[t];
                        const bool has = std::any_of(list.begin(), list.end(), [&](const TrimLine& l) { return l.a == line.a && l.b == line.b; });
                        if (!has && list.size() < MaxTrimLines)
                            list.push_back(line);
                    }
                }
            for (uint32_t t = 0; t < triangles; ++t)
            {
                if (lines[t].empty())
                    continue;
                trimStart[t] = static_cast<uint32_t>(mesh->trims.size());
                mesh->trims.push_back(static_cast<uint32_t>(std::min<size_t>(lines[t].size(), MaxTrimLines)));
                for (size_t i = 0; i < lines[t].size() && i < MaxTrimLines; ++i)
                    mesh->trims.insert(mesh->trims.end(), { lines[t][i].a, lines[t][i].b, lines[t][i].otherA, lines[t][i].otherB });
            }
            if (!all.empty() || missed || openRims)
                spdlog::info("VirtualGeometry: {}: {} outside corner edges trimmed by the other face{}; rounded normals: {} "
                    "bridged to the other face, {} curtained from the edge; {} open edges curtained from the edge", s.name, all.size(),
                    missed ? fmt::format(", {} with another mesh not", missed) : std::string(), bridges, rims, openRims);
        }

        // The trim lines' places as the GPU reads them: bytes from the mesh's corner 0, after the corners and patches
        void PlaceTrims()
        {
            const uint32_t base = static_cast<uint32_t>(mesh->corners.size() * sizeof(Corner) + mesh->patches.size() * sizeof(Patch));
            for (Patch& p : mesh->patches)
                if (p.trim != TrimNone)
                    p.trim = base + p.trim * 4u;
        }

        // The point at barycentrics (b1, b2) of triangle t, named by where it lies
        uint32_t PointOf(uint32_t t, float b1, float b2)
        {
            const float b0 = 1.0f - b1 - b2;
            const auto& c = corners[t];
            std::array<uint32_t, 4> key{};
            V3 pos;
            std::array<float, 2> uv{};
            const auto corner = [&](uint32_t id)
            {
                key = { 0u, id, 0u, 0u };
                pos = CornerPos(id);
                uv = { mesh->corners[id].uv[0], mesh->corners[id].uv[1] };
            };
            // Along the edge between corners ca and cb, wb the weight of cb: from the lower id
            const auto along = [&](uint32_t ca, uint32_t cb, float wa, float wb)
            {
                const uint32_t lo = std::min(ca, cb), hi = std::max(ca, cb);
                const float tau = ca < cb ? wb : wa;
                key = { 1u, lo, hi, Bits(tau) };
                const Corner& l = mesh->corners[lo];
                const Corner& h = mesh->corners[hi];
                pos = CornerPos(lo) * (1.0f - tau) + CornerPos(hi) * tau;
                uv = { l.uv[0] * (1.0f - tau) + h.uv[0] * tau, l.uv[1] * (1.0f - tau) + h.uv[1] * tau };
            };
            if (b1 == 0.0f && b2 == 0.0f)
                corner(c[0]);
            else if (b1 == 1.0f && b2 == 0.0f)
                corner(c[1]);
            else if (b1 == 0.0f && b2 == 1.0f)
                corner(c[2]);
            else if (b2 == 0.0f)
                along(c[0], c[1], b0, b1);
            else if (b0 == 0.0f)
                along(c[1], c[2], b1, b2);
            else if (b1 == 0.0f)
                along(c[2], c[0], b2, b0);
            else
            {
                key = { 2u, t, Bits(b1), Bits(b2) };
                pos = CornerPos(c[0]) * b0 + CornerPos(c[1]) * b1 + CornerPos(c[2]) * b2;
                const Corner& x = mesh->corners[c[0]];
                const Corner& y = mesh->corners[c[1]];
                const Corner& z = mesh->corners[c[2]];
                uv = { x.uv[0] * b0 + y.uv[0] * b1 + z.uv[0] * b2, x.uv[1] * b0 + y.uv[1] * b1 + z.uv[1] * b2 };
            }
            const auto [it, added] = pointIds.try_emplace(key, static_cast<uint32_t>(pointPos.size()));
            if (added)
            {
                pointPos.push_back(pos);
                pointUv.push_back(uv);
            }
            return it->second;
        }

        // The parent's edge a work triangle's edge e lies on (0..2), 3: inside it
        uint32_t BaseEdge(const Work& w, uint32_t e) const
        {
            const float* a = w.b[e];
            const float* b = w.b[(e + 1) % 3];
            if (a[1] == 0.0f && b[1] == 0.0f)
                return 0u;
            if (1.0f - a[0] - a[1] == 0.0f && 1.0f - b[0] - b[1] == 0.0f)
                return 1u;
            if (a[0] == 0.0f && b[0] == 0.0f)
                return 2u;
            return 3u;
        }

        bool SmoothAcross(const Work& w, uint32_t e) const
        {
            const uint32_t k = BaseEdge(w, e);
            return k == 3u || (smooth[w.parent] & (1u << k)) != 0;
        }

        float EdgeLength(const Work& w, uint32_t e) const
        {
            return Length(pointPos[w.pt[(e + 1) % 3]] - pointPos[w.pt[e]]);
        }

        // The longest edge, the same from both triangles on it: by length, then by its points
        uint32_t Longest(const Work& w) const
        {
            uint32_t best = 0;
            float bestLength = -1.0f;
            uint64_t bestKey = 0;
            for (uint32_t e = 0; e < 3; ++e)
            {
                const float l = EdgeLength(w, e);
                const uint64_t key = PairKey(w.pt[e], w.pt[(e + 1) % 3]);
                if (l > bestLength || (l == bestLength && key > bestKey))
                {
                    best = e;
                    bestLength = l;
                    bestKey = key;
                }
            }
            return best;
        }

        void Link(uint32_t id)
        {
            const Work& w = work[id];
            for (uint32_t e = 0; e < 3; ++e)
            {
                auto& slots = adjacent.try_emplace(PairKey(w.pt[e], w.pt[(e + 1) % 3]), std::array<uint32_t, 2>{ None, None }).first->second;
                if (slots[0] == None)
                    slots[0] = id;
                else if (slots[1] == None)
                    slots[1] = id;
            }
        }

        void Unlink(uint32_t id)
        {
            const Work& w = work[id];
            for (uint32_t e = 0; e < 3; ++e)
            {
                const auto it = adjacent.find(PairKey(w.pt[e], w.pt[(e + 1) % 3]));
                if (it == adjacent.end())
                    continue;
                for (auto& slot : it->second)
                    if (slot == id)
                        slot = None;
            }
        }

        // The triangle across edge e where it is smooth
        uint32_t Neighbour(uint32_t id, uint32_t e) const
        {
            const Work& w = work[id];
            if (!SmoothAcross(w, e))
                return None;
            const auto it = adjacent.find(PairKey(w.pt[e], w.pt[(e + 1) % 3]));
            if (it == adjacent.end())
                return None;
            for (uint32_t other : it->second)
                if (other != None && other != id && work[other].alive && SmoothAcross(work[other], EdgeIndex(work[other], w.pt[e], w.pt[(e + 1) % 3])))
                    return other;
            return None;
        }

        static uint32_t EdgeIndex(const Work& w, uint32_t a, uint32_t b)
        {
            for (uint32_t e = 0; e < 3; ++e)
            {
                const uint32_t x = w.pt[e], y = w.pt[(e + 1) % 3];
                if ((x == a && y == b) || (x == b && y == a))
                    return e;
            }
            return 0;
        }

        std::vector<uint32_t> queue;
        float limit = 0.0f;

        // Split while an edge spans more texels of the map than a patch dices (patchTexels), in the triangle's own
        // mapping, and the triangle is longer than patchUnits
        bool Needs(const Work& w) const
        {
            float texels = 0.0f;
            const float mw = static_cast<float>(s.mapWidth), mh = static_cast<float>(s.mapHeight);
            for (uint32_t e = 0; e < 3; ++e)
            {
                const auto& a = pointUv[w.pt[e]];
                const auto& b = pointUv[w.pt[(e + 1) % 3]];
                const float du = (b[0] - a[0]) * mw, dv = (b[1] - a[1]) * mh;
                texels = std::max(texels, std::sqrt(du * du + dv * dv));
            }
            return texels > settings.patchTexels && EdgeLength(w, Longest(w)) > limit;
        }

        void Push(uint32_t id)
        {
            if (Needs(work[id]))
                queue.push_back(id);
        }

        void Bisect(uint32_t id, uint32_t e)
        {
            Work w = work[id];
            const uint32_t a = e, b = (e + 1) % 3, c = (e + 2) % 3;
            const float m1 = (w.b[a][0] + w.b[b][0]) * 0.5f, m2 = (w.b[a][1] + w.b[b][1]) * 0.5f;
            const uint32_t m = PointOf(w.parent, m1, m2);
            Unlink(id);
            work[id].alive = false;
            Work x{ w.parent, { w.pt[a], m, w.pt[c] }, { { w.b[a][0], w.b[a][1] }, { m1, m2 }, { w.b[c][0], w.b[c][1] } }, true };
            Work y{ w.parent, { m, w.pt[b], w.pt[c] }, { { m1, m2 }, { w.b[b][0], w.b[b][1] }, { w.b[c][0], w.b[c][1] } }, true };
            const uint32_t xi = static_cast<uint32_t>(work.size());
            work.push_back(x);
            work.push_back(y);
            Link(xi);
            Link(xi + 1);
            Push(xi);
            Push(xi + 1);
        }

        // Longest-edge propagation: the triangle's longest edge is split together with the neighbour's, once that
        // neighbour's longest edge is the same one
        void RefineOne(uint32_t start)
        {
            std::vector<uint32_t> path{ start };
            while (!path.empty() && work.size() < MaxPatches * 2)
            {
                const uint32_t t = path.back();
                if (!work[t].alive)
                {
                    path.pop_back();
                    continue;
                }
                if (t == start && path.size() == 1 && !Needs(work[t]))
                    break;
                const uint32_t e = Longest(work[t]);
                const uint32_t n = Neighbour(t, e);
                if (n == None)
                {
                    Bisect(t, e);
                    path.pop_back();
                    continue;
                }
                const uint32_t ne = Longest(work[n]);
                if (PairKey(work[n].pt[ne], work[n].pt[(ne + 1) % 3]) == PairKey(work[t].pt[e], work[t].pt[(e + 1) % 3]))
                {
                    Bisect(t, e);
                    Bisect(n, ne);
                    path.pop_back();
                    continue;
                }
                if (path.size() > 4096)
                {
                    Bisect(t, e);   // never: the path's edges grow strictly
                    path.pop_back();
                    continue;
                }
                path.push_back(n);
            }
        }

        void Refine(uint32_t triangles)
        {
            limit = std::max(settings.patchUnits / std::max(s.maxScale, 1e-3f), 1e-3f);
            work.reserve(triangles * 2);
            for (uint32_t t = 0; t < triangles; ++t)
            {
                Work w{ t, {}, { { 0.0f, 0.0f }, { 1.0f, 0.0f }, { 0.0f, 1.0f } }, true };
                for (uint32_t k = 0; k < 3; ++k)
                    w.pt[k] = PointOf(t, w.b[k][0], w.b[k][1]);
                work.push_back(w);
                Link(t);
            }
            for (uint32_t t = 0; t < triangles; ++t)
                if (!flat[t])
                    Push(t);
            for (size_t i = 0; i < queue.size() && work.size() < MaxPatches * 2; ++i)
            {
                const uint32_t id = queue[i];
                if (work[id].alive && !flat[work[id].parent])
                    RefineOne(id);
            }
            if (work.size() >= MaxPatches * 2)
                spdlog::warn("VirtualGeometry: {} stopped splitting at {} patches", s.name, MaxPatches);
        }

        void Collect()
        {
            std::unordered_map<uint64_t, uint32_t> edgeIds;
            std::vector<float> pointTexels(pointPos.size(), 0.0f);
            const float w = static_cast<float>(s.mapWidth), h = static_cast<float>(s.mapHeight);
            const float depth = std::fabs(s.floorHeight * s.scale);
            for (const Work& wk : work)
            {
                if (!wk.alive)
                    continue;
                const uint32_t id = static_cast<uint32_t>(mesh->patches.size());
                Patch p{};
                p.parent = wk.parent;
                for (int k = 0; k < 3; ++k)
                {
                    p.corners[k] = corners[wk.parent][k];
                    p.bary[k][0] = wk.b[k][0];
                    p.bary[k][1] = wk.b[k][1];
                    p.points[k] = wk.pt[k];
                }
                const bool isFlat = flat[wk.parent] != 0;
                const uint32_t seams = wk.parent < s.seams.size() ? s.seams[wk.parent] : 7u;
                p.flags = isFlat ? PatchFlat : 0u;
                p.trim = isFlat ? TrimNone : trimStart[wk.parent];
                for (uint32_t k = 0; k < 3; ++k)
                    if (bulge[wk.parent] & (1u << k))
                        p.flags |= PatchSmoothEdge << k;
                PatchInfo info{};
                float texels = 0.0f, length = 0.0f;
                for (uint32_t e = 0; e < 3; ++e)
                {
                    const uint32_t k = BaseEdge(wk, e);
                    p.flags |= k << (PatchBaseEdgeShift + 2 * e);
                    // A seam of the parent: a curtain, unless it meets another relief in an outside corner (there only where
                    // rounded normals open a slit: a bridge to the other face). From the flat edge in an inside corner, and
                    // on a rounded open edge (Lines: the face beside it parted from it along the normals)
                    const bool rimmed = (rim[wk.parent] & (1u << k)) != 0;
                    if (!isFlat && k < 3 && !(smooth[wk.parent] & (1u << k)) && !(seams & (ReliefConvex << k)))
                    {
                        p.flags |= PatchCurtain << e;
                        if ((seams & (ReliefConcave << k)) || rimmed)
                            p.flags |= PatchCurtainFlat << e;
                    }
                    else if (!isFlat && k < 3 && (seams & (ReliefConvex << k)))
                    {
                        if (bridge[wk.parent] & (1u << k))
                            p.flags |= (PatchCurtain | PatchBridge) << e;
                        else if (rimmed)
                            p.flags |= (PatchCurtain | PatchCurtainFlat) << e;
                    }
                    const uint32_t a = wk.pt[e], b = wk.pt[(e + 1) % 3];
                    const auto [it, added] = edgeIds.try_emplace(PairKey(a, b), static_cast<uint32_t>(mesh->edges.size()));
                    if (added)
                    {
                        Edge edge{};
                        edge.a = std::min(a, b);
                        edge.b = std::max(a, b);
                        const V3 pa = pointPos[edge.a], pb = pointPos[edge.b];
                        std::memcpy(edge.pa, &pa, 12);
                        std::memcpy(edge.pb, &pb, 12);
                        const float du = (pointUv[edge.b][0] - pointUv[edge.a][0]) * w, dv = (pointUv[edge.b][1] - pointUv[edge.a][1]) * h;
                        edge.texels = std::sqrt(du * du + dv * dv);
                        edge.patches[0] = id;
                        edge.patches[1] = None;
                        mesh->edges.push_back(edge);
                    }
                    else if (mesh->edges[it->second].patches[1] == None)
                        mesh->edges[it->second].patches[1] = id;
                    info.edges[e] = it->second;
                    texels = std::max(texels, mesh->edges[it->second].texels);
                    length = std::max(length, EdgeLength(wk, e));
                }
                info.texels = texels;
                info.length = length;
                const V3 p0 = pointPos[wk.pt[0]], p1 = pointPos[wk.pt[1]], p2 = pointPos[wk.pt[2]];
                const V3 c = (p0 + p1 + p2) * (1.0f / 3.0f);
                info.center[0] = c.x;
                info.center[1] = c.y;
                info.center[2] = c.z;
                info.radius = std::max({ Length(p0 - c), Length(p1 - c), Length(p2 - c) }) + depth * 1.5f +
                    (settings.smooth ? 0.25f * length : 0.0f);
                for (int k = 0; k < 3; ++k)
                    pointTexels[wk.pt[k]] = std::max(pointTexels[wk.pt[k]], texels);
                mesh->patches.push_back(p);
                mesh->info.push_back(info);
            }
            mesh->points = static_cast<uint32_t>(pointPos.size());
            // A corner's height from the mip where the largest patch on it is a couple of texels: the same for every
            // patch on it, near or far
            for (Patch& p : mesh->patches)
            {
                p.pointMips = 0;
                for (int k = 0; k < 3; ++k)
                {
                    const float t = std::max(pointTexels[p.points[k]], 1.0f);
                    const int mip = std::clamp(static_cast<int>(std::floor(std::log2(t))) - 1, 0, static_cast<int>(mesh->topMip));
                    p.pointMips |= static_cast<uint32_t>(mip) << (8 * k);
                }
            }
        }

        static uint32_t Spread(uint32_t v)
        {
            v &= 0x3FF;
            v = (v | (v << 16)) & 0x030000FF;
            v = (v | (v << 8)) & 0x0300F00F;
            v = (v | (v << 4)) & 0x030C30C3;
            v = (v | (v << 2)) & 0x09249249;
            return v;
        }

        // Sections: the patches in Morton order of their centres, a run of them each
        void Group()
        {
            const size_t n = mesh->patches.size();
            if (n == 0)
                return;
            V3 lo{ 1e30f, 1e30f, 1e30f }, hi{ -1e30f, -1e30f, -1e30f };
            for (const PatchInfo& i : mesh->info)
            {
                lo = { std::min(lo.x, i.center[0]), std::min(lo.y, i.center[1]), std::min(lo.z, i.center[2]) };
                hi = { std::max(hi.x, i.center[0]), std::max(hi.y, i.center[1]), std::max(hi.z, i.center[2]) };
            }
            const V3 size = hi - lo;
            const float extent = std::max({ size.x, size.y, size.z, 1e-6f });
            std::vector<std::pair<uint32_t, uint32_t>> order(n);
            for (size_t i = 0; i < n; ++i)
            {
                const PatchInfo& info = mesh->info[i];
                const auto q = [&](float v, float l) { return static_cast<uint32_t>(std::clamp((v - l) / extent, 0.0f, 1.0f) * 1023.0f); };
                order[i] = { Spread(q(info.center[0], lo.x)) | (Spread(q(info.center[1], lo.y)) << 1) | (Spread(q(info.center[2], lo.z)) << 2),
                             static_cast<uint32_t>(i) };
            }
            std::stable_sort(order.begin(), order.end());
            std::vector<uint32_t> newIndex(n);
            std::vector<Patch> patches(n);
            std::vector<PatchInfo> info(n);
            for (size_t i = 0; i < n; ++i)
            {
                newIndex[order[i].second] = static_cast<uint32_t>(i);
                patches[i] = mesh->patches[order[i].second];
                info[i] = mesh->info[order[i].second];
            }
            mesh->patches = std::move(patches);
            mesh->info = std::move(info);
            for (Edge& e : mesh->edges)
                for (uint32_t& p : e.patches)
                    if (p != None)
                        p = newIndex[p];
            const uint32_t per = std::max(settings.sectionPatches, 1u);
            for (uint32_t first = 0; first < n; first += per)
            {
                Section sec{};
                sec.first = first;
                sec.count = std::min<uint32_t>(per, static_cast<uint32_t>(n) - first);
                V3 smin{ 1e30f, 1e30f, 1e30f }, smax{ -1e30f, -1e30f, -1e30f };
                for (uint32_t i = first; i < first + sec.count; ++i)
                {
                    const PatchInfo& pi = mesh->info[i];
                    smin = { std::min(smin.x, pi.center[0] - pi.radius), std::min(smin.y, pi.center[1] - pi.radius), std::min(smin.z, pi.center[2] - pi.radius) };
                    smax = { std::max(smax.x, pi.center[0] + pi.radius), std::max(smax.y, pi.center[1] + pi.radius), std::max(smax.z, pi.center[2] + pi.radius) };
                }
                const V3 c = (smin + smax) * 0.5f;
                sec.center[0] = c.x;
                sec.center[1] = c.y;
                sec.center[2] = c.z;
                float r = 0.0f;
                for (uint32_t i = first; i < first + sec.count; ++i)
                {
                    const PatchInfo& pi = mesh->info[i];
                    r = std::max(r, Length(V3{ pi.center[0], pi.center[1], pi.center[2] } - c) + pi.radius);
                }
                sec.radius = r;
                mesh->sections.push_back(sec);
            }
        }
    };

    template <typename T>
    void WriteVector(std::ofstream& out, const std::vector<T>& v)
    {
        const uint32_t n = static_cast<uint32_t>(v.size());
        out.write(reinterpret_cast<const char*>(&n), sizeof(n));
        if (n)
            out.write(reinterpret_cast<const char*>(v.data()), static_cast<std::streamsize>(sizeof(T) * n));
    }

    template <typename T>
    bool ReadVector(std::ifstream& in, std::vector<T>& v, uint32_t limit)
    {
        uint32_t n = 0;
        if (!in.read(reinterpret_cast<char*>(&n), sizeof(n)) || n > limit)
            return false;
        v.resize(n);
        return n == 0 || static_cast<bool>(in.read(reinterpret_cast<char*>(v.data()), static_cast<std::streamsize>(sizeof(T) * n)));
    }

    constexpr uint32_t CacheMagic = 0x31434756;   // "VGC1"
}

uint64_t pt::vg::SourceHash(const Source& source, const BakeSettings& settings)
{
    Hasher h;
    h.Value(BakeVersion);
    h.Bytes(source.vertices.data(), source.vertices.size() * sizeof(float));
    h.Bytes(source.indices.data(), source.indices.size() * sizeof(uint32_t));
    h.Bytes(source.seams.data(), source.seams.size() * sizeof(uint32_t));
    h.Value(source.scale);
    h.Value(source.unitsPerTexel);
    h.Value(source.floorHeight);
    h.Bytes(source.rowU, sizeof(source.rowU));
    h.Bytes(source.rowV, sizeof(source.rowV));
    h.Value(source.mapWidth);
    h.Value(source.mapHeight);
    h.Value(source.maxScale);
    h.Value(settings.smooth);
    h.Value(settings.smoothAngle);
    h.Value(settings.patchUnits);
    h.Value(settings.patchTexels);
    h.Value(settings.sectionPatches);
    return h.h;
}

std::shared_ptr<pt::vg::Mesh> pt::vg::Bake(const Source& source, const BakeSettings& settings, uint64_t hash)
{
    Baker baker(source, settings);
    return baker.Run(hash);
}

std::filesystem::path pt::vg::CachePath(const std::string& map)
{
    std::string name = map.empty() ? std::string("unknown") : map;
    for (char& c : name)
        if (c == '\\' || c == '/' || c == ':' || c == '*' || c == '?' || c == '"' || c == '<' || c == '>' || c == '|')
            c = '_';
    return sExePath.parent_path() / "EnhancedSCCT" / "VGCache" / (name + ".vgc");
}

bool pt::vg::LoadCache(const std::filesystem::path& path, std::unordered_map<uint64_t, std::shared_ptr<Mesh>>& out)
{
    std::ifstream in(path, std::ios::binary);
    if (!in)
        return false;
    uint32_t magic = 0, version = 0, count = 0;
    if (!in.read(reinterpret_cast<char*>(&magic), 4) || !in.read(reinterpret_cast<char*>(&version), 4) ||
        !in.read(reinterpret_cast<char*>(&count), 4) || magic != CacheMagic || version != BakeVersion)
        return false;
    constexpr uint32_t Limit = 64u << 20;
    for (uint32_t i = 0; i < count; ++i)
    {
        auto m = std::make_shared<Mesh>();
        if (!in.read(reinterpret_cast<char*>(&m->hash), 8) || !in.read(reinterpret_cast<char*>(&m->scale), 4) ||
            !in.read(reinterpret_cast<char*>(&m->floorHeight), 4) || !in.read(reinterpret_cast<char*>(&m->topMip), 4) ||
            !in.read(reinterpret_cast<char*>(&m->points), 4) || !in.read(reinterpret_cast<char*>(&m->baseTriangles), 4) ||
            !ReadVector(in, m->corners, Limit) || !ReadVector(in, m->patches, Limit) || !ReadVector(in, m->info, Limit) ||
            !ReadVector(in, m->edges, Limit) || !ReadVector(in, m->sections, Limit) || !ReadVector(in, m->trims, Limit) ||
            m->info.size() != m->patches.size())
            return false;
        out[m->hash] = std::move(m);
    }
    return true;
}

bool pt::vg::SaveCache(const std::filesystem::path& path, const std::unordered_map<uint64_t, std::shared_ptr<Mesh>>& meshes)
{
    std::error_code ec;
    std::filesystem::create_directories(path.parent_path(), ec);
    std::filesystem::path temp = path;
    temp += ".tmp";
    {
        std::ofstream out(temp, std::ios::binary | std::ios::trunc);
        if (!out)
            return false;
        const uint32_t count = static_cast<uint32_t>(meshes.size());
        out.write(reinterpret_cast<const char*>(&CacheMagic), 4);
        out.write(reinterpret_cast<const char*>(&BakeVersion), 4);
        out.write(reinterpret_cast<const char*>(&count), 4);
        for (const auto& [hash, m] : meshes)
        {
            out.write(reinterpret_cast<const char*>(&m->hash), 8);
            out.write(reinterpret_cast<const char*>(&m->scale), 4);
            out.write(reinterpret_cast<const char*>(&m->floorHeight), 4);
            out.write(reinterpret_cast<const char*>(&m->topMip), 4);
            out.write(reinterpret_cast<const char*>(&m->points), 4);
            out.write(reinterpret_cast<const char*>(&m->baseTriangles), 4);
            WriteVector(out, m->corners);
            WriteVector(out, m->patches);
            WriteVector(out, m->info);
            WriteVector(out, m->edges);
            WriteVector(out, m->sections);
            WriteVector(out, m->trims);
        }
        if (!out)
            return false;
    }
    std::filesystem::rename(temp, path, ec);
    if (ec)
    {
        std::filesystem::remove(path, ec);
        std::filesystem::rename(temp, path, ec);
    }
    return !ec;
}
