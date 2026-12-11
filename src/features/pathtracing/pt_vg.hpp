#pragma once

#include <cstdint>
#include <filesystem>
#include <memory>
#include <string>
#include <unordered_map>
#include <vector>

// Virtual geometry (Graphics.PathTracingVirtualGeometry): a relief mesh (displace.hlsl, relief.hlsli) traced as real
// triangles, made finer near the camera and coarser away from it, instead of as boxes whose relief each ray looks for.
// The bake (pt_vg_bake.cpp, on the CPU, once per mesh and kept on disk) welds the mesh, tells its smooth edges from its
// seams and splits its larger triangles into patches by conforming longest-edge bisection; at run time each patch is
// diced on the GPU (vg.hlsl) into a grid as fine as its distance asks, its points displaced by the relief map, and its
// patches go into acceleration structures a section of the mesh's place at a time (pt_backend_scene.cpp).
//   Smooth edges join without cracks: both sides take the same points along them (the edge's own factor, its points at
//   the same parameter from the same corners) and the same heights (the edge's own mip).
//   A seam (an open border, a hard edge, a texture seam, another mesh going on) hangs a curtain from the relief's border
//   down to its floor, which closes any gap to what lies beyond; in an inside corner from the flat edge; in an outside
//   corner with another relief none, as the boxes' cut faces had it (relief.hlsli ReliefCutFaces).
//   An outside corner with another face of the mesh (Trim, Graphics.PathTracingVirtualGeometryCorners): each face's
//   points that stand out of the other's solid, above its relief at the edge, are taken back onto it, so the two carve
//   each other as one block would and the corner's outline shows the relief (a brick wall's end its mortar). The lines go
//   to every triangle on their ends' corners too, so the smooth neighbours there are taken back alike.
//   Smoothing (Graphics.PathTracingVirtualGeometrySmooth): a mesh with smooth vertex normals bulges between its corners
//   as its normals say (PN triangles), so a low mesh's round shapes come out round; a hard edge stays straight.
namespace pt::vg
{
    // Bump when the bake's output changes: the cache files of older bakes are not read
    constexpr uint32_t BakeVersion = 11;

    // Seam bits of the relief block (displace.hlsl)
    constexpr uint32_t ReliefFlat      = 64u;
    constexpr uint32_t ReliefContinued = 2048u;
    constexpr uint32_t ReliefConcave   = 16384u;
    constexpr uint32_t ReliefConvex    = 131072u;

    // Patch flags (vg.hlsl PATCH_*)
    constexpr uint32_t PatchFlat          = 1u;          // traced flat: a stretched or degenerate triangle
    constexpr uint32_t PatchCurtain       = 2u;          // bits 1..3: patch edge e hangs a curtain
    constexpr uint32_t PatchCurtainFlat   = 16u;         // bits 4..6: ...from the flat edge, not the border
    constexpr uint32_t PatchBaseEdgeShift = 8;           // bits 8..13: per patch edge the parent's edge it lies on, 3: none
    constexpr uint32_t PatchSmoothEdge    = 1u << 16;    // bits 16..18: the parent's edge e bulges (PN)
    constexpr uint32_t PatchBridge        = 1u << 20;    // bits 20..22: patch edge e's curtain reaches the other face's relief

    // A relief mesh as the bake reads it (object space)
    struct Source
    {
        std::vector<float>    vertices;   // 8 floats a vertex: position, normal (0: none), texture coordinates
        std::vector<uint32_t> indices;    // triangle list, 0-based
        std::vector<uint32_t> seams;      // per triangle its seam word (displace.hlsl CornersCS, LinkCS)
        float    scale = 0.0f;            // the relief header's: object units per texel of height
        float    unitsPerTexel = 0.0f;
        float    floorHeight = 0.0f;      // the lowest height, texels (<= 0)
        float    rowU[4]{}, rowV[4]{};    // the relief map's coordinates from the vertex's
        uint32_t mapWidth = 0, mapHeight = 0;
        float    maxScale = 1.0f;         // the largest object to world scale of its places
        std::string name;                 // for the log
    };

    struct Corner                         // 32 bytes, the GPU's corner record
    {
        float position[3];
        float normal[3];                  // the displacement's direction (unnormalized, as the vertex's)
        float uv[2];                      // in the relief map
    };

    struct Patch                          // 64 bytes, the GPU's patch record (vg.hlsl LoadPatch)
    {
        uint32_t parent;                  // the mesh's triangle it lies in
        uint32_t corners[3];              // the parent's corners (Corner ids), its v0 v1 v2
        float    bary[3][2];              // the patch's corners in the parent: barycentrics 1 and 2
        uint32_t flags;                   // Patch*
        uint32_t pointMips;               // per corner the mip its height comes from, 8 bits each
        uint32_t points[3];               // its corners as points of the mesh: along an edge, the lower one first
        uint32_t trim;                    // bytes from the mesh's corner 0 to its parent's trim lines (Mesh::trims), TrimNone: none
    };

    // An outside corner's edge with another face of the mesh (vg.hlsl Trim): the edge's ends as this side's corners, and as
    // the other face's (its normals and relief coordinates there). 16 bytes.
    struct TrimLine
    {
        uint32_t a, b;                    // Corner ids of the edge's ends, this side
        uint32_t otherA, otherB;          // ...the other face's corners on them
    };
    constexpr uint32_t MaxTrimLines = 4;  // a triangle's at most: its own edges' and its corners' neighbours'
    constexpr uint32_t TrimNone = UINT32_MAX;
    static_assert(sizeof(Patch) == 64);

    struct Edge                           // a patch edge (CPU): its factor is the same from both sides
    {
        uint32_t a, b;                    // points, a < b
        float    pa[3], pb[3];            // their positions, object space (flat)
        float    texels;                  // its length in texels of the relief map's mip 0
        uint32_t patches[2];              // the one or two patches it bounds (UINT32_MAX: none)
    };

    struct PatchInfo                      // per patch (CPU)
    {
        uint32_t edges[3];                // e0 p0-p1, e1 p1-p2, e2 p2-p0
        float    texels;                  // its longest edge, in texels of mip 0
        float    length;                  // ...in object units
        float    center[3];               // object space: a sphere holding it, displaced
        float    radius;
    };

    struct Section                        // patches of a mesh near each other: one acceleration structure a place
    {
        uint32_t first, count;            // into Mesh::patches
        float    center[3];
        float    radius;
    };

    struct Mesh
    {
        uint64_t hash = 0;                // its source's (SourceHash)
        float    scale = 0.0f, floorHeight = 0.0f;
        uint32_t topMip = 0;              // the relief map's last mip
        std::vector<Corner>    corners;
        std::vector<Patch>     patches;
        std::vector<PatchInfo> info;
        std::vector<Edge>      edges;
        std::vector<Section>   sections;
        std::vector<uint32_t>  trims;     // per parent with lines: their count, then the lines (TrimLine words)
        uint32_t points = 0;
        uint32_t baseTriangles = 0;
    };

    struct BakeSettings
    {
        bool  smooth = true;              // PN triangles where the normals are smooth
        float smoothAngle = 50.0f;        // degrees: an edge whose normals differ more stays straight
        float patchUnits = 8.0f;          // world units a patch spans at most...
        float patchTexels = 256.0f;       // ...or this many texels, whichever is more: a patch is at least a triangle
                                          // when diced, so the level's patches are its least triangles (vg.hlsl dices
                                          // one up to 256 segments a side, a texel each)
        uint32_t sectionPatches = 64;
    };

    // The source's hash with the settings and BakeVersion: a cached mesh with it is this bake's result
    uint64_t SourceHash(const Source& source, const BakeSettings& settings);
    std::shared_ptr<Mesh> Bake(const Source& source, const BakeSettings& settings, uint64_t hash);

    // The level's cache: one file of all its baked meshes (EnhancedSCCT\VGCache\<map>.vgc in the game's folder)
    std::filesystem::path CachePath(const std::string& map);
    bool LoadCache(const std::filesystem::path& path, std::unordered_map<uint64_t, std::shared_ptr<Mesh>>& out);
    bool SaveCache(const std::filesystem::path& path, const std::unordered_map<uint64_t, std::shared_ptr<Mesh>>& meshes);
}
