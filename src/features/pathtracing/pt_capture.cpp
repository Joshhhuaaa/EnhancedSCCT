#include "stdafx.h"
#include "common.hpp"
#include "config.hpp"
#include "feature.hpp"
#include "scct_addrs.h"
#include "scct_globals.hpp"
#include "pathtracing.hpp"
#include "pt_device.hpp"
#include "pt_hdr_output.hpp"
#include "pt_light_level.hpp"
#include "pt_raster.hpp"
#include "pt_fog_survey.hpp"
#include "pt_level_settings.hpp"
#include "pt_volume_fog.hpp"
#include "pt_material.hpp"
#include "pt_material_overrides.hpp"
#include "pt_scene.hpp"
#include "pt_timing.hpp"

#include <d3d9.h>
#include <chrono>
#include <cstring>
#include <optional>
#include <span>
#include <unordered_map>
#include <unordered_set>
#include <utility>

bool EditorLaunchRequested();

static Config::Value bPtNativeWaterGlass("Graphics", "PathTracingNativeWaterGlass", false);

// Capture of the main 3D view for the path tracer.
// RenderLevel (cdecl: FSceneNode*, FRenderInterface*, int) draws one view; the sky zone is a nested call. Its opaque
// lists go through DrawOpaque (cdecl, 3 args): on the SM3 path a depth prepass (PassMode 1, colour writes off), then
// the lit pass (PassMode 0) where each object gets a base draw (ONE/ZERO or no blending, RGBA written) followed by
// additive light draws. DrawTranslucent follows. Shadow maps, projectors and glow are drawn outside DrawOpaque.
// Draws reach D3D in FD3DRenderInterface::DrawPrimitive / DrawIndexedPrimitive (vtable slots 16 / 17). The device is
// PUREDEVICE, so state is read after the draw from UD3DRenderDevice's mirrors of what it applied.

namespace
{
    namespace ri
    {
        constexpr ptrdiff_t RenderDevice = 0x1A4;
        constexpr ptrdiff_t LocalToWorld = 0x1D0;   // FMatrix
    }

    namespace dev
    {
        constexpr ptrdiff_t DynamicVertices = 0x40AC;   // FD3DDynamicVertexStream*, D3D buffer at +0x24
        constexpr ptrdiff_t DynamicIndices  = 0x40B0;
        constexpr ptrdiff_t DynamicBuffer   = 0x24;
        constexpr ptrdiff_t BackBuffer      = 0x4B8C;
        constexpr ptrdiff_t SceneColor      = 0x4BF4;   // swapped for its MSAA surface by hdr_msaa
        constexpr ptrdiff_t Direct3DDevice  = 0x4D3C;
        constexpr ptrdiff_t States          = 0x5358;   // DWORD per engine render state index
        constexpr ptrdiff_t Streams         = 0x5668;   // { VB, stride } x 4, offsets are always 0
        constexpr ptrdiff_t Indices         = 0x568C;
        constexpr ptrdiff_t Textures        = 0x5690;
        constexpr ptrdiff_t StreamCount     = 0x56D4;
        constexpr ptrdiff_t BaseVertex      = 0x56D8;
        constexpr ptrdiff_t VertexShader     = 0x56E4;
        constexpr ptrdiff_t Declaration     = 0x56EC;
    }

    // Engine render state indices into dev::States
    enum State { Cull = 1, ColorWrite = 2, DepthWrite = 4, SrcBlend = 7, DestBlend = 8,
                 AlphaTest = 9, AlphaBlend = 10, AlphaFunc = 11, AlphaRef = 12 };

    namespace node
    {
        constexpr ptrdiff_t Viewport       = 0x04;
        constexpr ptrdiff_t WorldToCamera  = 0x0C;
        constexpr ptrdiff_t CameraToScreen = 0x8C;
        constexpr ptrdiff_t ViewOrigin     = 0x1CC;
        constexpr ptrdiff_t Model          = 0x220;   // the level's UModel
        constexpr ptrdiff_t ViewZone       = 0x228;   // 0: RenderLevel walks every zone instead of the portals from the camera's
        constexpr ptrdiff_t RenderState    = 0x234;   // what RenderLevel saw (0xA34 bytes), set as it starts; null before
    }

    // The render state a skipped nested view is left with. The game's routine that nests a view (a mirror's, a warp
    // zone's) reads the state RenderLevel made for it once the view is drawn: a flag per zone the view saw (+0x8BC, one per
    // zone of the level), and two lists (+0x840, +0x8DC). Left null, it crashed there (the bank, walking about). All zero
    // here: no zone seen, both lists empty, so the routine adds nothing to the view that nests it.
    namespace skipped
    {
        constexpr ptrdiff_t ZoneSeen = 0x8BC;
        alignas(16) uint8_t state[0xA34]{};
        // Indexed up to a count of the level's the routine reads (not known exactly): far more than any level has. Only
        // read, so it stays zero.
        uint32_t zoneSeen[1 << 18]{};
    }

    constexpr ptrdiff_t ModelNumZones = 0x118;
    constexpr ptrdiff_t ViewportPrecaching = 0x198;   // RenderLevel puts no frustum in the zone volumes (10AFA3CD)

    constexpr ptrdiff_t ViewportActor = 0x30;
    constexpr ptrdiff_t RendMap = 0x428;            // PlayerController.RendMap
    constexpr ptrdiff_t EngineClient = 0x44;
    constexpr ptrdiff_t ClientViewports = 0x2C;
    constexpr ptrdiff_t EngineLevel = 0x17C;
    constexpr ptrdiff_t LevelActors = 0x28;

    template <typename T>
    T Read(const void* base, ptrdiff_t offset)
    {
        T value;
        std::memcpy(&value, static_cast<const uint8_t*>(base) + offset, sizeof(T));
        return value;
    }

    struct Attributes
    {
        pt::Attribute position, normal, texcoord, color;
        uint64_t layoutHash = 0;
        pt::Attribute blendIndices, blendWeights;
        bool skinned = false;
    };

    struct SeenDraw
    {
        uint32_t index = 0;
        int      score = -1;
    };

    struct UvRegs
    {
        int baseReg = -1;
        int normalReg = -1;
        int packedNormalReg = -1;   // `dp4 o0.z, r*, cN`: the environment passes' normal map UV, in o0.zw
    };

    // The constants of the game's ocean grid vertex shader (OceanGrid); -1: not that shader
    struct GridRegs
    {
        int x = -1, y = -1, clamp = -1;
        bool Valid() const { return x >= 0 && y >= 0 && clamp >= 0; }
    };

    struct
    {
        int depth = 0;
        bool main = false;        // inside the main view's RenderLevel (tracing active)
        bool mainViewport = false;// inside the main gameplay viewport (even when PT is bypassed via F6)
        bool opaque = false;      // inside its DrawOpaque
        bool translucent = false; // inside its DrawTranslucent
        bool dirty = false;       // draws captured since the last composite
        unsigned thermalPasses = 0;
        std::unordered_set<pt::VisionMode> loggedFrames;
        std::unordered_set<pt::VisionMode> loggedFailures;
        uint8_t* renderInterface = nullptr;   // the main view's
        uintptr_t level = 0, levelInfo = 0;
        // A save was loaded (GameLoaded). One in the map that is already loaded restores it in place: the level and
        // its LevelInfo keep their addresses, so only this tells CheckLevel that the level is new
        bool saveLoaded = false;
        const uint32_t* primitives = nullptr;   // engine primitive type -> D3DPRIMITIVETYPE
        std::unordered_map<IDirect3DVertexDeclaration9*, Attributes> declarations;
        std::unordered_map<IDirect3DResource9*, uint64_t> bufferIds;
        std::unordered_map<IDirect3DVertexShader9*, bool> skinShaders;
        std::unordered_map<IDirect3DVertexShader9*, UvRegs> uvConstRegs;
        std::unordered_map<IDirect3DVertexShader9*, bool> colourShaders;   // ReadsVertexColour
        std::unordered_map<IDirect3DVertexShader9*, GridRegs> gridShaders;   // OceanGrid
        std::shared_ptr<pt::SkinPalette> palette;
        const uint8_t* paletteOwner = nullptr;
        std::unordered_map<uint64_t, SeenDraw> seenDraws;
        std::unordered_map<uint64_t, float> depthMasks;
        // Reflective/refractive translucent surfaces (SCX_glass_material, SCX_water_material, SCX_reflection_material)
        // captured during DrawTranslucent and fed into the next frame's TLAS so they get RT reflections/refraction & F8 picking.
        std::vector<pt::DrawPacket> nextTranslucentDraws;
        std::unordered_set<uint64_t> tracedTranslucentKeys;
        std::unordered_set<uint64_t> tracedTranslucentMats;
        std::unordered_map<uint64_t, uint32_t> seenTranslucentThisFrame;   // into nextTranslucentDraws
        std::unordered_set<uint64_t> loggedGlass;   // glass materials whose passes were logged this level
        std::unordered_set<uint64_t> loggedGlow;    // glow and particle materials whose passes were logged (LogGlowPass)
        bool composited = false;   // the main view's composite has run in this frame: what it draws now is the next frame's
        bool glassOverSkyPending = false;           // the sky zone is drawing over this frame's composite
        bool tracedView = false;                    // the main view was traced (pt_hdr_output.cpp takes its highlights)
        // The survey's translucent surfaces, added to the frame when it ends
        std::vector<pt::DrawPacket> surveyTranslucent;
        std::unordered_map<uint64_t, uint32_t> surveyTranslucentIndex;
        // Capture diagnostics, logged once per level
        uint32_t composites = 0;
        uint32_t levelFrames = 0;   // traced frames since the level changed (PathTracing_LevelPreparing)
        uint64_t rejectBlend = 0, rejectNoUv = 0, rejectAdditive = 0, decalDraws = 0, texgenDraws = 0;
        // The survey: the whole level drawn unseen now and then (Survey)
        bool     survey = false;        // inside it
        int      surveyNested = 0;      // in a view it nests (the sky zone), which is never traced
        uint32_t surveys = 0;           // done in this level
        uint32_t framesToSurvey = 0;    // until the level's survey
        // The survey's sky (pt::Capture::LevelSky): the survey draws every zone, the sky zones' meshes among them, which
        // are taken as the game's sky view takes its own (SurveySkyDraw); the sky camera from the view it nests first
        int      surveySkyZone = 0;     // the zone of that view, 0 while the survey nested none
        bool     surveySky = false;     // a survey draw is being taken as a sky draw
        std::vector<pt::Lights::SkyZone> surveySkyZones;           // the level's sky zones, while the survey runs
        std::shared_ptr<const pt::MeshZones> surveyMeshZones;      // the zone of each static mesh place, while it runs
        std::vector<std::pair<size_t, const void*>> surveySkyTaken;   // the sky draws it took: nextSkyDraws index, zone
        // The sky zone: the main view's first nested view. The game draws it after the trace, so its draws and camera
        // go into the next frame, for the rays that leave the world (pt_shared.hlsli SkyRay)
        bool     sky = false;           // inside it
        uint32_t nestedViews = 0;       // in the main view this frame
        // The level's SkyZoneInfos, read once a level: a nested view drawn from none of them is a mirror's or a warp
        // zone's, which the game does not draw while tracing (the rays trace the reflection)
        std::vector<pt::Lights::SkyZone> levelSkyZones;
        bool     levelSkyZonesRead = false;
        bool     mirrorSetup = false;   // between a level mirror's first pass and the mirror view it would nest
        std::vector<pt::DrawPacket> nextSkyDraws;
        std::unordered_map<uint64_t, SeenDraw> skySeen;   // into nextSkyDraws
        pt::SkyCamera nextSkyCamera;
        // The level's sky camera, as the game last drew the zone in it (pt::Capture::LevelSky): the frames that do not
        // draw the zone take it. The game draws the zone only while it thinks the sky is on screen, and without it every
        // reflection out of the level was black: the bank's courtyard floor went dark as the camera turned down to it.
        pt::SkyCamera levelSkyCamera;
    } s;

    Config::Value bPtLevelSky("Graphics", "PathTracingLevelSky", 1);

    // One survey a level (loading a save loads the level again), a few frames in: until then only what the game draws is
    // traced (the lamps out of view give no light). It stalls that frame (about 100 ms on Kokubo Sosho), which so close
    // to the load passes with it, and it is not repeated: the tracer drops what goes away on its own.
    constexpr uint32_t SurveyFirstFrames = 3;


    SafetyHookInline shRenderLevel{}, shOpaque{}, shEmfWorld{}, shTranslucent{}, shDraw{}, shDrawIndexed{}, shSkinPalette{};
    SafetyHookMid shGameLoaded{};

    uint8_t* RenderDevice(const uint8_t* renderInterface)
    {
        return Read<uint8_t*>(renderInterface, ri::RenderDevice);
    }

    IDirect3DDevice9* Device(const uint8_t* renderDevice)
    {
        return Read<IDirect3DDevice9*>(renderDevice, dev::Direct3DDevice);
    }

    uint64_t Hash(const void* data, size_t size, uint64_t h = 14695981039346656037ull)
    {
        for (size_t i = 0; i < size; i++)
            h = (h ^ static_cast<const uint8_t*>(data)[i]) * 1099511628211ull;
        return h;
    }

    const Attributes& Describe(IDirect3DVertexDeclaration9* declaration)
    {
        auto [it, added] = s.declarations.try_emplace(declaration);
        if (!added)
            return it->second;

        D3DVERTEXELEMENT9 elements[MAXD3DDECLLENGTH + 1];
        UINT count = 0;
        if (FAILED(declaration->GetDeclaration(elements, &count)))
            return it->second;
        it->second.layoutHash = Hash(elements, count * sizeof(*elements));
        for (UINT i = 0; i < count && elements[i].Stream != 0xFF; i++)
        {
            const auto& e = elements[i];
            if (e.Usage == D3DDECLUSAGE_BLENDWEIGHT || e.Usage == D3DDECLUSAGE_BLENDINDICES)
                it->second.skinned = true;
            pt::Attribute a{ static_cast<uint8_t>(e.Stream), e.Offset, static_cast<D3DDECLTYPE>(e.Type) };
            if (e.UsageIndex != 0 || e.Stream >= pt::MaxStreams)
                continue;
            if (e.Usage == D3DDECLUSAGE_BLENDINDICES)
                it->second.blendIndices = a;
            else if (e.Usage == D3DDECLUSAGE_BLENDWEIGHT)
                it->second.blendWeights = a;
            else if (e.Usage == D3DDECLUSAGE_POSITION)
                it->second.position = a;
            else if (e.Usage == D3DDECLUSAGE_NORMAL)
                it->second.normal = a;
            else if (e.Usage == D3DDECLUSAGE_TEXCOORD)
                it->second.texcoord = a;
            else if (e.Usage == D3DDECLUSAGE_COLOR)
                it->second.color = a;
        }
        // Without a normal the traced relief goes along its triangles' faces (displace.hlsl FaceNormal): once per layout,
        // what it has instead
        static std::unordered_set<uint64_t> normalLess;
        if (it->second.normal.type == D3DDECLTYPE_UNUSED && normalLess.insert(it->second.layoutHash).second)
        {
            std::string list;
            for (UINT i = 0; i < count && elements[i].Stream != 0xFF; i++)
                list += fmt::format("{}{}.{} type {} (stream {}, offset {})", list.empty() ? "" : ", ", elements[i].Usage,
                    elements[i].UsageIndex, elements[i].Type, elements[i].Stream, elements[i].Offset);
            spdlog::info("PtCapture: a vertex layout without a normal (usage.index): {}", list);
        }
        return it->second;
    }

    void* DynamicBuffer(const uint8_t* renderDevice, ptrdiff_t field)
    {
        auto stream = Read<const uint8_t*>(renderDevice, field);
        return stream ? Read<void*>(stream, dev::DynamicBuffer) : nullptr;
    }

    bool IsDummyWhite(IDirect3DBaseTexture9* tex)
    {
        if (!tex || tex->GetType() != D3DRTYPE_TEXTURE)
            return false;
        D3DSURFACE_DESC desc{};
        if (FAILED(static_cast<IDirect3DTexture9*>(tex)->GetLevelDesc(0, &desc)))
            return false;
        return desc.Width <= 8 && desc.Height <= 8 &&
            (desc.Format == D3DFMT_A8R8G8B8 || desc.Format == D3DFMT_X8R8G8B8);
    }

    IDirect3DBaseTexture9* BaseTexture(const uint8_t* rd)
    {
        auto base = Read<IDirect3DBaseTexture9*>(rd, dev::Textures);
        if (!base || base->GetType() != D3DRTYPE_TEXTURE || IsDummyWhite(base))
            return nullptr;
        return base;
    }

    // Detects environment reflection cubemaps bound by non-SM3 reflective shaders (mirrors, chrome, glass, water).
    // Stage 3 is skipped because SCCT uses stage 3 for its light attenuation cubemap.
    bool HasEnvironmentCubemap(const uint8_t* rd)
    {
        for (int stage : { 0, 1, 2, 4, 5, 6, 7, 8, 9 })
        {
            auto tex = Read<IDirect3DBaseTexture9*>(rd, dev::Textures + stage * sizeof(IDirect3DBaseTexture9*));
            if (tex && tex->GetType() == D3DRTYPE_CUBETEXTURE)
                return true;
        }
        return false;
    }

    uint64_t FallbackMaterialHash(IDirect3DBaseTexture9* albedo, bool hasCube)
    {
        if (!albedo)
            return hasCube ? 0xC0BE0001ull : 0ull;
        if (albedo->GetType() != D3DRTYPE_TEXTURE)
            return 0xC0BE0002ull;
        D3DSURFACE_DESC desc{};
        if (FAILED(static_cast<IDirect3DTexture9*>(albedo)->GetLevelDesc(0, &desc)))
            return 0;
        const uint32_t key[]{ desc.Width, desc.Height, static_cast<uint32_t>(desc.Format),
            static_cast<IDirect3DTexture9*>(albedo)->GetLevelCount(), hasCube ? 1u : 0u };
        return Hash(key, sizeof(key));
    }

    float ComputeAlphaRef(uint32_t refByte, uint32_t alphaFunc)
    {
        const uint32_t r = refByte & 0xFF;
        if (alphaFunc == D3DCMP_GREATER)
            return std::clamp((r + 0.5f) / 255.0f, 0.5f / 255.0f, 1.0f);
        return std::clamp(r / 255.0f, 1.0f / 255.0f, 1.0f);
    }

    int MaterialScore(const pt::DrawPacket& p, bool isAdditivePass)
    {
        int score = 0;
        if (p.sm3Material) score += 100;
        if (p.albedo && !IsDummyWhite(p.albedo)) score += 40;
        if (p.normalMap) score += 25;
        if (p.heightMap) score += 15;
        if (p.specularMap) score += 10;
        if (p.envReflectivity > 0.01f) score += 10;
        if (p.emissiveMap) score += 8;
        if (p.blend == pt::Blend::Masked) score += 5;
        if (!isAdditivePass) score += 2;
        // Any lit pass of an object is what the game shows of it: an unlit pass drawn before it is overdrawn
        if (p.unlit) score -= 1000;
        return score;
    }

    uint64_t BufferId(IDirect3DResource9* buffer, bool& dynamic)
    {
        if (!buffer)
            return 0;
        auto [it, inserted] = s.bufferIds.try_emplace(buffer, 0);
        if (inserted)
        {
            // COM addresses can be recycled while the level's old BLAS is still cached.
            static constexpr GUID tag{ 0xe9bcbb78, 0x5775, 0x47e6, {0xa8,0x33,0x31,0xb7,0xd4,0x24,0x8e,0x28} };
            static uint64_t nextId = 1;
            DWORD size = sizeof(uint64_t);
            uint64_t id = 0;
            if (SUCCEEDED(buffer->GetPrivateData(tag, &id, &size)) && size == sizeof(id))
                it->second = id;
            else if (SUCCEEDED(buffer->SetPrivateData(tag, &nextId, sizeof(nextId), 0)))
                it->second = nextId++;
        }
        if (!it->second)
        {
            dynamic = true;
            return reinterpret_cast<uintptr_t>(buffer);
        }
        return it->second;
    }

    // Layout-independent draw identity: same VB/IB + range + quantized transform. Deduplicates multi-pass draws even when
    // ambient/depth/SM3 passes use different vertex declarations.
    uint64_t InstanceKey(const uint32_t (&range)[7], uint64_t indices, uint64_t positions, const pt::Float4x4& localToWorld)
    {
        uint64_t idHash = Hash(range, sizeof(range));
        idHash = Hash(&indices, sizeof(indices), idHash);
        idHash = Hash(&positions, sizeof(positions), idHash);
        int32_t qMat[16];
        for (int r = 0; r < 4; ++r)
        {
            const float scale = (r == 3) ? 100.0f : 1000.0f;
            for (int c = 0; c < 4; ++c)
                qMat[r * 4 + c] = static_cast<int32_t>(std::lround(std::clamp(localToWorld.m[r][c] * scale, -2e9f, 2e9f)));
        }
        return Hash(qMat, sizeof(qMat), idHash);
    }

    void IdentifyGeometry(pt::DrawPacket& p, const uint8_t* rd, uint64_t layoutHash)
    {
        const auto dynamicVertices = DynamicBuffer(rd, dev::DynamicVertices);
        const auto dynamicIndices = DynamicBuffer(rd, dev::DynamicIndices);
        p.dynamic |= dynamicIndices && p.indexBuffer == dynamicIndices;
        const uint32_t range[]{ static_cast<uint32_t>(p.primitive), static_cast<uint32_t>(p.baseVertex), p.startIndex,
            p.primitiveCount, p.minIndex, p.numVertices, static_cast<uint32_t>(p.indexFormat) };
        p.geometryKey = Hash(range, sizeof(range), layoutHash);
        const auto indices = BufferId(p.indexBuffer, p.dynamic);
        p.geometryKey = Hash(&indices, sizeof(indices), p.geometryKey);
        uint64_t posBufId = 0;
        for (auto attribute : { p.position, p.normal, p.texcoord })
        {
            if (attribute.type == D3DDECLTYPE_UNUSED)
                continue;
            const auto& stream = p.streams[attribute.stream];
            const auto vertices = BufferId(stream.buffer, p.dynamic);
            if (attribute.stream == p.position.stream && posBufId == 0)
                posBufId = vertices;
            p.geometryKey = Hash(&vertices, sizeof(vertices), p.geometryKey);
            p.geometryKey = Hash(&stream.stride, sizeof(stream.stride), p.geometryKey);
            p.dynamic |= dynamicVertices && stream.buffer == dynamicVertices;
        }

        p.instanceKey = InstanceKey(range, indices, posBufId, p.localToWorld);
    }

    // The draw's instance key (IdentifyGeometry) from the render device's state, for the raster layers to find its
    // displaced mesh by
    uint64_t RedrawInstanceKey(const uint8_t* self, const uint8_t* rd, const pt::Raster::Draw& draw)
    {
        auto declaration = Read<IDirect3DVertexDeclaration9*>(rd, dev::Declaration);
        if (!declaration)
            return 0;
        const auto& attributes = Describe(declaration);
        if (attributes.position.type == D3DDECLTYPE_UNUSED || attributes.position.stream >= pt::MaxStreams)
            return 0;
        bool dynamic = false;
        D3DFORMAT indexFormat = pt::DrawPacket{}.indexFormat;
        IDirect3DIndexBuffer9* indexBuffer = nullptr;
        if (draw.indexed)
        {
            indexBuffer = Read<IDirect3DIndexBuffer9*>(rd, dev::Indices);
            D3DINDEXBUFFER_DESC desc{};
            if (!indexBuffer || FAILED(indexBuffer->GetDesc(&desc)))
                return 0;
            indexFormat = desc.Format;
        }
        const uint32_t range[]{ static_cast<uint32_t>(draw.primitive), static_cast<uint32_t>(draw.baseVertex), draw.start,
            draw.count, draw.minIndex, draw.numVertices, static_cast<uint32_t>(indexFormat) };
        const auto indices = BufferId(indexBuffer, dynamic);
        const auto positions = BufferId(Read<IDirect3DVertexBuffer9*>(rd, dev::Streams + 8 * attributes.position.stream), dynamic);
        pt::Float4x4 localToWorld;
        std::memcpy(&localToWorld, self + ri::LocalToWorld, sizeof(localToWorld));
        return InstanceKey(range, indices, positions, localToWorld);
    }

    bool ReadStreams(pt::DrawPacket& p, const uint8_t* rd)
    {
        const auto streams = std::min<uint32_t>(Read<uint32_t>(rd, dev::StreamCount), pt::MaxStreams);
        for (uint32_t i = 0; i < streams; i++)
        {
            p.streams[i].buffer = Read<IDirect3DVertexBuffer9*>(rd, dev::Streams + 8 * i);
            p.streams[i].stride = Read<uint32_t>(rd, dev::Streams + 8 * i + 4);
            D3DVERTEXBUFFER_DESC desc{};
            if (p.streams[i].buffer && SUCCEEDED(p.streams[i].buffer->GetDesc(&desc)) && (desc.Usage & D3DUSAGE_DYNAMIC))
                p.dynamic = true;
        }
        return p.position.stream < streams && p.streams[p.position.stream].buffer;
    }

    uint64_t MaterialRange(const pt::DrawPacket& draw)
    {
        const uint32_t range[]{ static_cast<uint32_t>(draw.primitive), draw.startIndex, draw.primitiveCount,
            static_cast<uint32_t>(draw.baseVertex), draw.minIndex, draw.numVertices };
        auto key = Hash(range, sizeof(range));
        key = Hash(&draw.indexBuffer, sizeof(draw.indexBuffer), key);
        const auto& position = draw.streams[draw.position.stream];
        key = Hash(&position.buffer, sizeof(position.buffer), key);
        return Hash(&draw.localToWorld, sizeof(draw.localToWorld), key);
    }

    bool ReadIndices(pt::DrawPacket& draw, const uint8_t* rd, uint32_t minIndex, uint32_t numVertices)
    {
        if (numVertices == 0)
            return true;
        draw.indexBuffer = Read<IDirect3DIndexBuffer9*>(rd, dev::Indices);
        D3DINDEXBUFFER_DESC desc{};
        if (!draw.indexBuffer || FAILED(draw.indexBuffer->GetDesc(&desc)))
            return false;
        draw.indexFormat = desc.Format;
        draw.dynamic |= (desc.Usage & D3DUSAGE_DYNAMIC) != 0;
        draw.baseVertex = Read<int32_t>(rd, dev::BaseVertex);
        draw.minIndex = minIndex;
        draw.numVertices = numVertices;
        return true;
    }

    // Detects `dp4 o0.x, v*, cN` (Base UV) and `dp4 o1.x, v*, cM` (Normal/Height UV) in a D3D9 SM3 vertex shader.
    UvRegs UvTransformRegisters(IDirect3DVertexShader9* shader)
    {
        if (!shader)
            return {};
        auto [it, added] = s.uvConstRegs.try_emplace(shader);
        if (!added)
            return it->second;

        UINT bytes = 0;
        if (FAILED(shader->GetFunction(nullptr, &bytes)) || bytes % sizeof(DWORD) || bytes > 65536 || bytes < 8)
            return {};
        std::vector<DWORD> words(bytes / sizeof(DWORD));
        if (FAILED(shader->GetFunction(words.data(), &bytes)))
            return {};

        // vs_1_x tokens carry no instruction length: there an instruction's parameters are the tokens after it with bit 31
        // set (the glass and sky shaders: `dp4 oT0.x, v3, c12`)
        const bool sm1 = D3DSHADER_VERSION_MAJOR(words[0]) < 2;
        size_t i = 1; // skip version token
        while (i < words.size())
        {
            const DWORD tok = words[i];
            const DWORD op = tok & D3DSI_OPCODE_MASK;
            if (op == D3DSIO_END)
                break;
            if (op == D3DSIO_COMMENT)
            {
                const DWORD commentLen = (tok & D3DSI_COMMENTSIZE_MASK) >> D3DSI_COMMENTSIZE_SHIFT;
                i += 1 + commentLen;
                continue;
            }
            DWORD instLen = (tok & D3DSI_INSTLENGTH_MASK) >> D3DSI_INSTLENGTH_SHIFT;
            if (sm1)
            {
                instLen = 0;
                while (i + 1 + instLen < words.size() && (words[i + 1 + instLen] & 0x80000000u))
                    ++instLen;
            }
            if (op == D3DSIO_DP4 && instLen >= 3 && i + 3 < words.size())
            {
                const DWORD dst  = words[i + 1];
                const DWORD src1 = words[i + 3];
                const DWORD dstType = ((dst & D3DSP_REGTYPE_MASK) >> D3DSP_REGTYPE_SHIFT) |
                                      ((dst & D3DSP_REGTYPE_MASK2) >> D3DSP_REGTYPE_SHIFT2);
                const DWORD dstNum  = dst & D3DSP_REGNUM_MASK;
                const DWORD dstMask = (dst >> 16) & 0xF;
                const DWORD src1Type = ((src1 & D3DSP_REGTYPE_MASK) >> D3DSP_REGTYPE_SHIFT) |
                                       ((src1 & D3DSP_REGTYPE_MASK2) >> D3DSP_REGTYPE_SHIFT2);
                const DWORD src1Num  = src1 & D3DSP_REGNUM_MASK;
                const DWORD src0 = words[i + 2];
                const DWORD src0Type = ((src0 & D3DSP_REGTYPE_MASK) >> D3DSP_REGTYPE_SHIFT) |
                                       ((src0 & D3DSP_REGTYPE_MASK2) >> D3DSP_REGTYPE_SHIFT2);
                if (dstType == D3DSPR_OUTPUT && dstMask == 1 && src1Type == D3DSPR_CONST && src1Num <= 254 &&
                    (!sm1 || src0Type == D3DSPR_INPUT))
                {
                    if (dstNum == 0 && it->second.baseReg < 0)
                        it->second.baseReg = static_cast<int>(src1Num);
                    else if (dstNum == 1 && it->second.normalReg < 0)
                        it->second.normalReg = static_cast<int>(src1Num);
                }
                else if (!sm1 && dstType == D3DSPR_OUTPUT && dstNum == 0 && dstMask == 4 && src1Type == D3DSPR_CONST &&
                         src1Num <= 254 && it->second.packedNormalReg < 0)
                    it->second.packedNormalReg = static_cast<int>(src1Num);
            }
            i += 1 + instLen;
        }
        return it->second;
    }

    // Whether a vertex shader declares a colour input (dcl_color): the glass base pass variant that adds the vertex colour
    // to its lights and multiplies its opacity by the vertex alpha. The other variant ignores the colour stream.
    bool ReadsVertexColour(IDirect3DVertexShader9* shader)
    {
        if (!shader)
            return false;
        auto [it, added] = s.colourShaders.try_emplace(shader, false);
        if (!added)
            return it->second;
        UINT bytes = 0;
        if (FAILED(shader->GetFunction(nullptr, &bytes)) || bytes % sizeof(DWORD) || bytes > 65536 || bytes < 8)
            return false;
        std::vector<DWORD> words(bytes / sizeof(DWORD));
        if (FAILED(shader->GetFunction(words.data(), &bytes)))
            return false;
        const bool sm1 = D3DSHADER_VERSION_MAJOR(words[0]) < 2;
        for (size_t i = 1; i < words.size(); )
        {
            const DWORD tok = words[i];
            const DWORD op = tok & D3DSI_OPCODE_MASK;
            if (op == D3DSIO_END)
                break;
            if (op == D3DSIO_COMMENT)
            {
                i += 1 + ((tok & D3DSI_COMMENTSIZE_MASK) >> D3DSI_COMMENTSIZE_SHIFT);
                continue;
            }
            DWORD instLen = (tok & D3DSI_INSTLENGTH_MASK) >> D3DSI_INSTLENGTH_SHIFT;
            if (sm1)
            {
                instLen = 0;
                while (i + 1 + instLen < words.size() && (words[i + 1 + instLen] & 0x80000000u))
                    ++instLen;
            }
            // dcl: a usage token (usage in bits 0..4), then the input register
            if (op == D3DSIO_DCL && instLen >= 2 && i + 2 < words.size())
            {
                const DWORD reg = words[i + 2];
                const DWORD regType = ((reg & D3DSP_REGTYPE_MASK) >> D3DSP_REGTYPE_SHIFT) |
                                      ((reg & D3DSP_REGTYPE_MASK2) >> D3DSP_REGTYPE_SHIFT2);
                if ((words[i + 1] & D3DSP_DCL_USAGE_MASK) == D3DDECLUSAGE_COLOR && regType == D3DSPR_INPUT)
                {
                    it->second = true;
                    break;
                }
            }
            i += 1 + instLen;
        }
        return it->second;
    }

    // The game's ocean (the lighthouse's Ocean_LGH, vs_1_1): its position stream holds grid points (u, v) as SHORT2, and
    // the shader places them in the object's space:
    //     dp3 rT.x, (u, v, 1), cX     dp3 rT.y, (u, v, 1), cY     max rT.xy, rT, cC.xyyy     min rT.xy, rT, cC.zwww
    //     ... rT.z = its waves ...    m4x4 oPos, rT, c8
    // Found by that shape: the register oPos is made from, set in x and y by dp3 with constants, clamped by one.
    GridRegs OceanGrid(IDirect3DVertexShader9* shader)
    {
        if (!shader)
            return {};
        auto [it, added] = s.gridShaders.try_emplace(shader);
        if (!added)
            return it->second;
        UINT bytes = 0;
        if (FAILED(shader->GetFunction(nullptr, &bytes)) || bytes % sizeof(DWORD) || bytes > 65536 || bytes < 8)
            return {};
        std::vector<DWORD> words(bytes / sizeof(DWORD));
        if (FAILED(shader->GetFunction(words.data(), &bytes)) || D3DSHADER_VERSION_MAJOR(words[0]) >= 2)
            return {};

        auto regType = [](DWORD r) { return ((r & D3DSP_REGTYPE_MASK) >> D3DSP_REGTYPE_SHIFT) | ((r & D3DSP_REGTYPE_MASK2) >> D3DSP_REGTYPE_SHIFT2); };
        auto regNum = [](DWORD r) { return static_cast<int>(r & D3DSP_REGNUM_MASK); };
        struct Op { DWORD op; DWORD dst, src0, src1; };
        std::vector<Op> ops;
        for (size_t i = 1; i < words.size(); )
        {
            const DWORD tok = words[i];
            const DWORD op = tok & D3DSI_OPCODE_MASK;
            if (op == D3DSIO_END)
                break;
            if (op == D3DSIO_COMMENT)
            {
                i += 1 + ((tok & D3DSI_COMMENTSIZE_MASK) >> D3DSI_COMMENTSIZE_SHIFT);
                continue;
            }
            // vs_1_x: an instruction's parameters are the tokens after it with bit 31 set
            DWORD len = 0;
            while (i + 1 + len < words.size() && (words[i + 1 + len] & 0x80000000u))
                ++len;
            if (len >= 3)
                ops.push_back({ op, words[i + 1], words[i + 2], words[i + 3] });
            i += 1 + len;
        }

        int position = -1;
        for (const auto& o : ops)
            if (o.op == D3DSIO_M4x4 && regType(o.dst) == D3DSPR_RASTOUT && regNum(o.dst) == 0 && regType(o.src0) == D3DSPR_TEMP)
                position = regNum(o.src0);
        if (position < 0)
            return {};
        GridRegs regs;
        int clampLow = -1, clampHigh = -1;
        for (const auto& o : ops)
        {
            if (regType(o.dst) != D3DSPR_TEMP || regNum(o.dst) != position || regType(o.src1) != D3DSPR_CONST)
                continue;
            const DWORD mask = (o.dst & D3DSP_WRITEMASK_ALL) >> 16;
            if (o.op == D3DSIO_DP3 && mask == 1)
                regs.x = regNum(o.src1);
            else if (o.op == D3DSIO_DP3 && mask == 2)
                regs.y = regNum(o.src1);
            else if (o.op == D3DSIO_MAX && mask == 3)
                clampLow = regNum(o.src1);
            else if (o.op == D3DSIO_MIN && mask == 3)
                clampHigh = regNum(o.src1);
        }
        if (clampLow >= 0 && clampLow == clampHigh)
            regs.clamp = clampLow;
        static std::unordered_set<IDirect3DVertexShader9*> logged;   // the cache is cleared every frame
        if (regs.Valid())
        {
            it->second = regs;
            if (logged.insert(shader).second)
                spdlog::info("PtCapture: vertex shader {} draws the ocean grid (c{} c{}, clamped by c{})", static_cast<void*>(shader),
                    regs.x, regs.y, regs.clamp);
        }
        return it->second;
    }

    bool RetailSkinShader(IDirect3DVertexShader9* shader)
    {
        if (!shader)
            return false;
        auto [it, added] = s.skinShaders.try_emplace(shader, false);
        if (!added)
            return it->second;

        UINT bytes = 0;
        if (FAILED(shader->GetFunction(nullptr, &bytes)) || bytes % sizeof(DWORD) || bytes > 65536)
            return false;
        std::vector<DWORD> words(bytes / sizeof(DWORD));
        if (words.empty() || FAILED(shader->GetFunction(words.data(), &bytes)))
            return false;
        size_t first = 1;
        while (first < words.size() && (words[first] & D3DSI_OPCODE_MASK) == D3DSIO_DCL)
            first += 1 + ((words[first] & D3DSI_INSTLENGTH_MASK) >> D3DSI_INSTLENGTH_SHIFT);

        // All nine retail SM2/SM3 skinned vertex shaders share the same 100 instruction DWORDs:
        // four weights times three palette rows, then dp4 of the input position with each row.
        constexpr size_t skinWords = 100;
        it->second = first <= words.size() && words.size() - first >= skinWords &&
            Hash(words.data() + first, skinWords * sizeof(DWORD)) == 0x08ed0fb70f9b9bd4ull;
        return it->second;
    }

    HRESULT __fastcall SetSkinPalette(uint8_t* self, void*, const pt::Float4* rows, uint32_t bones)
    {
        const auto hr = shSkinPalette.thiscall<HRESULT>(self, rows, bones);
        s.paletteOwner = self;
        if (FAILED(hr) || !rows || !bones || bones > pt::MaxPaletteRows / 3)
            s.palette.reset();
        else if (s.palette && s.palette.use_count() == 1)
            s.palette->assign(rows, rows + 3 * bones);
        else
            s.palette = std::make_shared<pt::SkinPalette>(rows, rows + 3 * bones);
        return hr;
    }

    // glow: a glow material's pass (Sam's goggles' lights), whose vertex shader is none of the retail skinned ones the
    // check knows; the palette the engine set for it is taken as it is
    bool BindSkin(pt::DrawPacket& draw, const Attributes& attributes, const uint8_t* renderInterface, const uint8_t* rd,
                  bool glow = false)
    {
        if (s.paletteOwner != renderInterface || !s.palette || attributes.blendIndices.type == D3DDECLTYPE_UNUSED ||
            attributes.blendWeights.type == D3DDECLTYPE_UNUSED ||
            (!glow && !RetailSkinShader(Read<IDirect3DVertexShader9*>(rd, dev::VertexShader))))
            return false;
        draw.palette = s.palette;
        draw.blendIndices = attributes.blendIndices;
        draw.blendWeights = attributes.blendWeights;
        draw.dynamic = true;
        return true;
    }

    void CaptureParallax(pt::DrawPacket& p, IDirect3DDevice9* device);

    // Diagnostics (PT_DIAG_DRAW=<text>): the captured packet of the first draw of each placed mesh whose material name
    // contains the text, 400 at most (DRAWDIAG), with the lights that reach it and the game's constants
    void DiagDrawPacket(const pt::DrawPacket& p, int uvReg, bool gotUvMatrix)
    {
        static const std::string want = [] {
            char b[128]{};
            const DWORD n = GetEnvironmentVariableA("PT_DIAG_DRAW", b, sizeof(b));
            return n > 0 && n < sizeof(b) ? std::string(b, n) : std::string{};
        }();
        static std::unordered_set<std::string> named;
        if (want.empty() || named.size() >= 400 || p.materialName.find(want) == std::string::npos ||
            !named.insert(fmt::format("{} {:.0f} {:.0f} {:.0f}", p.materialName, p.localToWorld.m[3][0], p.localToWorld.m[3][1],
                p.localToWorld.m[3][2])).second)
            return;
        std::string albedo = "none";
        if (p.albedo)
        {
            IDirect3DTexture9* tex = nullptr;
            D3DSURFACE_DESC desc{};
            if (SUCCEEDED(p.albedo->QueryInterface(__uuidof(IDirect3DTexture9), reinterpret_cast<void**>(&tex))) && tex)
            {
                tex->GetLevelDesc(0, &desc);
                albedo = fmt::format("{}x{} format {} levels {}", desc.Width, desc.Height, static_cast<int>(desc.Format), tex->GetLevelCount());
                tex->Release();
            }
            else
                albedo = fmt::format("type {}", static_cast<int>(p.albedo->GetType()));
        }
        spdlog::info("DRAWDIAG {} at {:.0f} {:.0f} {:.0f}: albedo {}, tint {:.3f} {:.3f} {:.3f} {:.3f}, texcoord type {} stream {} offset {}, uv reg {} matrix {} "
            "U {:.4g} {:.4g} {:.4g} {:.4g} V {:.4g} {:.4g} {:.4g} {:.4g}, normal map {}, sm3 {}, unlit {}, blend {}, two-sided {}, {} prims",
            p.materialName, p.localToWorld.m[3][0], p.localToWorld.m[3][1], p.localToWorld.m[3][2], albedo, p.tint.x, p.tint.y, p.tint.z, p.tint.w, static_cast<int>(p.texcoord.type), p.texcoord.stream,
            p.texcoord.offset, uvReg, gotUvMatrix, p.texcoordU.x, p.texcoordU.y, p.texcoordU.z, p.texcoordU.w, p.texcoordV.x,
            p.texcoordV.y, p.texcoordV.z, p.texcoordV.w, p.normalMap != nullptr, p.sm3Material, p.unlit, static_cast<int>(p.blend),
            p.twoSided, p.primitiveCount);
        // The lights whose radius reaches the mesh's origin
        const pt::Float3 at{ p.localToWorld.m[3][0], p.localToWorld.m[3][1], p.localToWorld.m[3][2] };
        for (const auto& light : pt::Capture::Current().lights)
        {
            const float dx = light.position.x - at.x, dy = light.position.y - at.y, dz = light.position.z - at.z;
            const float d = std::sqrt(dx * dx + dy * dy + dz * dz);
            if (light.kind == pt::LightKind::Directional || d < light.radius + 200.0f)
                spdlog::info("DRAWDIAG {} light: kind {} at {:.0f} {:.0f} {:.0f} ({:.0f} away), radius {:.0f}, colour {:.3f} {:.3f} {:.3f}, "
                    "direction {:.2f} {:.2f} {:.2f}, shadows {}", p.materialName, static_cast<int>(light.kind), light.position.x,
                    light.position.y, light.position.z, d, light.radius, light.color.x, light.color.y, light.color.z,
                    light.direction.x, light.direction.y, light.direction.z, light.castShadows);
        }
        // The game's constants for the draw: VS c123 / c125 (vertex-ambient scale and bias), PS c15 (ambient), PS c6..c13
        // (light colours)
        if (auto device = Device(RenderDevice(s.renderInterface)))
        {
            float vs[3][4]{}, ps[9][4]{};
            device->GetVertexShaderConstantF(123, &vs[0][0], 3);
            device->GetPixelShaderConstantF(6, &ps[0][0], 8);
            device->GetPixelShaderConstantF(15, &ps[8][0], 1);
            spdlog::info("DRAWDIAG {} constants: vs c123 {:.4f} {:.4f} {:.4f} c125 {:.4f} {:.4f} {:.4f}, ps c15 {:.4f} {:.4f} {:.4f}, "
                "c6 {:.4f} {:.4f} {:.4f} c7 {:.4f} {:.4f} {:.4f} c8 {:.4f} {:.4f} {:.4f} c10 {:.4f} {:.4f} {:.4f}",
                p.materialName, vs[0][0], vs[0][1], vs[0][2], vs[2][0], vs[2][1], vs[2][2], ps[8][0], ps[8][1], ps[8][2],
                ps[0][0], ps[0][1], ps[0][2], ps[1][0], ps[1][1], ps[1][2], ps[2][0], ps[2][1], ps[2][2], ps[4][0], ps[4][1], ps[4][2]);
        }
    }

    // The level's first virtual geometry bake (pt_vg.hpp, a worker thread): the game waits, showing its progress on the
    // back buffer, until it is done. Outside the game's scene: it is ended for the wait and begun again after.
    bool g_loadingHold = false;   // PathTracing_SetLoadingHold: the loading screen holds the game, this does not

    void HoldForVirtualGeometry(IDirect3DDevice9* device)
    {
        float progress = 0.0f;
        std::string status;
        if (!device || g_loadingHold || !pt::Backend::VirtualGeometryHolding(progress, status))
            return;
        IDirect3DSurface9* backBuffer = nullptr;
        if (FAILED(device->GetBackBuffer(0, 0, D3DBACKBUFFER_TYPE_MONO, &backBuffer)) || !backBuffer)
            return;
        IDirect3DSurface9* target = nullptr;
        device->GetRenderTarget(0, &target);
        D3DVIEWPORT9 viewport{};
        device->GetViewport(&viewport);
        spdlog::info("PathTracing: the game waits for the virtual geometry bake");
        const auto start = std::chrono::steady_clock::now();
        device->EndScene();
        while (pt::Backend::VirtualGeometryHolding(progress, status))
        {
            device->SetRenderTarget(0, backBuffer);
            if (SUCCEEDED(device->BeginScene()))
            {
                device->Clear(0, nullptr, D3DCLEAR_TARGET, D3DCOLOR_XRGB(0, 0, 0), 1.0f, 0);
                pt::MaterialOverrides::DrawProgress(device, "Building detailed geometry", progress,
                    fmt::format("{:.0f}%  {}", progress * 100.0f, status));
                device->EndScene();
            }
            device->Present(nullptr, nullptr, nullptr, nullptr);
            MSG msg;
            PeekMessageW(&msg, nullptr, 0, 0, PM_NOREMOVE);   // the window answers: no "not responding"
            Sleep(33);
        }
        device->SetRenderTarget(0, target ? target : backBuffer);
        device->SetViewport(&viewport);
        if (target)
            target->Release();
        backBuffer->Release();
        device->BeginScene();
        spdlog::info("PathTracing: the virtual geometry bake held the game {:.1f} s",
            std::chrono::duration<float>(std::chrono::steady_clock::now() - start).count());
    }

    // A pass of a level mirror: an SCX_reflection_material drawn outside the opaque and translucent lists
    bool MirrorSurfaceDraw(const uint8_t* renderInterface)
    {
        return !s.opaque && !s.translucent && !pt::UsesSensorMaterials(pt::Capture::Current().camera.vision) &&
            pt::Material::ActiveKind(renderInterface) == pt::Material::Kind::Reflection;
    }

    // A draw of the game's mirror routine in the main view, which writes nothing while tracing: the mirror's passes, and
    // what it draws between its first pass and the mirror view (a quad over the mirror's place). The view itself is not
    // drawn (SkippedNestedView); the rays trace the mirror.
    bool MirrorPass(const uint8_t* renderInterface)
    {
        if (!s.main || s.depth != 1 || renderInterface != s.renderInterface)
            return false;
        if (MirrorSurfaceDraw(renderInterface))
            return s.mirrorSetup = true;
        return s.mirrorSetup;
    }

    // A glow or particle material's pass, once per material a level: what the game's shader is given for it (its pixel
    // shader's first constants, its textures), against the material's bytes the capture takes its light from
    void LogGlowPass(const pt::DrawPacket& p, const uint8_t* renderInterface, const uint8_t* rd, bool lightenBlend)
    {
        if (s.loggedGlow.size() >= 160 || !s.loggedGlow.insert(p.materialHash ^ (p.glowOnly ? 1u : 0u)).second)
            return;
        auto device = Device(rd);
        bool unlit = false;
        float c[16]{};
        IDirect3DPixelShader9* ps = nullptr;
        if (SUCCEEDED(device->GetPixelShader(&ps)) && ps)
        {
            unlit = pt::Raster::UnlitShader(ps);
            device->GetPixelShaderConstantF(0, c, 4);
            ps->Release();
        }
        std::string stages;
        for (DWORD stage = 0; stage < 3; ++stage)
        {
            IDirect3DBaseTexture9* t = nullptr;
            if (FAILED(device->GetTexture(stage, &t)) || !t)
            {
                stages += fmt::format(" s{} none", stage);
                continue;
            }
            D3DSURFACE_DESC desc{};
            if (t->GetType() == D3DRTYPE_TEXTURE)
                static_cast<IDirect3DTexture9*>(t)->GetLevelDesc(0, &desc);
            stages += fmt::format(" s{} {}x{} type {}{}", stage, desc.Width, desc.Height, static_cast<int>(t->GetType()),
                t == p.glowTexture ? " (its base)" : "");
            t->Release();
        }
        spdlog::info("PtCapture: glow {} ({}{}{}): {}; colour {:.3f} {:.3f} {:.3f}; unlit shader {}, PS c0 {:.3f} {:.3f} {:.3f} {:.3f} "
            "c1 {:.3f} {:.3f} {:.3f} {:.3f} c2 {:.3f} {:.3f} {:.3f} {:.3f} c3 {:.3f} {:.3f} {:.3f} {:.3f};{}; vertex colour {}",
            p.materialName, p.glowParticle ? "particle" : "glow", lightenBlend ? ", lighten" : "", p.glowOnly ? ", alone" : ", on a surface",
            pt::Material::GlowDetails(renderInterface), p.glowColour.x, p.glowColour.y, p.glowColour.z, unlit,
            c[0], c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8], c[9], c[10], c[11], c[12], c[13], c[14], c[15], stages,
            p.color.type != D3DDECLTYPE_UNUSED);
    }

    // Two passes of one mesh: a surface pass makes it a surface (glowOnly off), a glow pass gives it its light
    void MergeGlow(pt::DrawPacket& into, const pt::DrawPacket& other)
    {
        into.glowOnly = into.glowOnly && other.glowOnly;
        if (into.glow || !other.glow)
            return;
        into.glow = true;
        into.glowParticle = other.glowParticle;
        into.glowSideFade = other.glowSideFade;
        into.glowColour = other.glowColour;
        into.glowTexture = other.glowTexture;
    }

    void CaptureDraw(const uint8_t* renderInterface, int engineType, uint32_t start, uint32_t primitives,
                     uint32_t minIndex, uint32_t numVertices)
    {
        const pt::Timing::Span span(pt::Timing::Cpu_Capture);
        // The game's interface (the OPSAT's 3D map): not the world (pt::Material::MenuDraw)
        if (pt::Material::MenuDraw(renderInterface))
            return;
        auto rd = RenderDevice(renderInterface);
        auto state = [rd](State i) { return Read<uint32_t>(rd, dev::States + 4 * i); };

        const bool sensor = pt::UsesSensorMaterials(pt::Capture::Current().camera.vision);
        const uint32_t alphaFunc = state(AlphaFunc);
        const uint32_t alphaRefByte = state(AlphaRef) & 0xFF;
        const bool alphaTestCuts = state(AlphaTest) &&
            ((alphaFunc == D3DCMP_GREATEREQUAL && alphaRefByte > 0) || alphaFunc == D3DCMP_GREATER);
        const bool maskPass = !sensor && alphaTestCuts && state(DepthWrite) && (state(ColorWrite) & 7) == 0;
        // A level mirror (SCX_reflection_material on the level's BSP) is never an opaque draw: the game draws it in its
        // mirror passes (stencil, depth, then the material over the mirror's view), whatever their states. Traced, it is a
        // mirror (pt::Material::Capture) and the game's passes write nothing (MirrorPass).
        const bool mirrorSurface = MirrorSurfaceDraw(renderInterface);
        // A glow or particle material's pass (pt::Material::Capture): what it adds is light (emissive lighting). Particles
        // also add with the lighten blend (fire, smoke, flares): dest + src * (1 - dest). The game draws a glow's base in
        // the opaque list, its glow passes outside the lists (before the composite) and again in the translucent list (left
        // to the game), its particles outside the lists after the composite (taken for the next frame).
        auto activeKind = sensor || !pt::Lights::EmissiveLighting() ? pt::Material::Kind::None
                                                                    : pt::Material::ActiveKind(renderInterface);
        // A particle, a beam or a halo card is light only with its switch (pt::Material::GlowLights): otherwise drawn as
        // without the emissive lighting
        if ((activeKind == pt::Material::Kind::Particle || activeKind == pt::Material::Kind::Glow) &&
            !pt::Material::GlowLights(renderInterface))
            activeKind = pt::Material::Kind::None;
        const bool glowMaterial = activeKind == pt::Material::Kind::Glow || activeKind == pt::Material::Kind::Particle;
        const bool lightenBlend = glowMaterial && state(AlphaBlend) && state(SrcBlend) == D3DBLEND_ONE &&
            state(DestBlend) == D3DBLEND_INVSRCCOLOR;
        const bool additiveGlow = glowMaterial && state(AlphaBlend) && state(SrcBlend) == D3DBLEND_ONE &&
            (state(DestBlend) == D3DBLEND_ONE || lightenBlend);
        if (!s.opaque && !maskPass && !mirrorSurface && !additiveGlow)
            return;
        if (!sensor && !maskPass && !mirrorSurface && (state(ColorWrite) & 7) != 7)
            return;
        const bool isAdditivePass = !mirrorSurface && state(AlphaBlend) && state(SrcBlend) == D3DBLEND_ONE && state(DestBlend) == D3DBLEND_ONE;
        // Alpha-blended decals (puddles, dirt, posters, blood) drawn over opaque geometry inside DrawOpaque. The traced
        // image replaces everything DrawOpaque wrote, so they have to be traced or they vanish.
        const bool isDecalBlend = !sensor && !maskPass && !mirrorSurface && state(AlphaBlend) &&
            state(SrcBlend) == D3DBLEND_SRCALPHA && state(DestBlend) == D3DBLEND_INVSRCALPHA;
        if (!sensor && !maskPass && !isDecalBlend && !mirrorSurface && !lightenBlend && state(AlphaBlend) &&
            (state(SrcBlend) != D3DBLEND_ONE || (state(DestBlend) != D3DBLEND_ZERO && state(DestBlend) != D3DBLEND_ONE)))
        {
            ++s.rejectBlend;
            return;
        }

        pt::DrawPacket p;
        // The sensor passes bind the heat/electronics lookup instead of a diffuse material.
        p.albedo = sensor ? nullptr : BaseTexture(rd);
        p.primitive = static_cast<D3DPRIMITIVETYPE>(s.primitives[engineType]);
        if (p.primitive != D3DPT_TRIANGLELIST && p.primitive != D3DPT_TRIANGLESTRIP && p.primitive != D3DPT_TRIANGLEFAN)
            return;

        auto declaration = Read<IDirect3DVertexDeclaration9*>(rd, dev::Declaration);
        if (!declaration)
            return;
        const auto& attributes = Describe(declaration);
        if (attributes.position.type == D3DDECLTYPE_UNUSED)
            return;
        auto vs = Read<IDirect3DVertexShader9*>(rd, dev::VertexShader);
        const UvRegs uvRegs = vs ? UvTransformRegisters(vs) : UvRegs{};
        // Terrain and other texgen meshes carry no TEXCOORD; their vertex shader projects the position through
        // the base UV matrix instead (dp4 o0.x, v0, cN), so the position stream doubles as the UV source.
        const bool texgenFromPosition = attributes.texcoord.type == D3DDECLTYPE_UNUSED && uvRegs.baseReg >= 0;
        if (!sensor && attributes.texcoord.type == D3DDECLTYPE_UNUSED && !texgenFromPosition)
        {
            ++s.rejectNoUv;
            return;
        }
        if (attributes.skinned && !BindSkin(p, attributes, renderInterface, rd, glowMaterial))
            return;
        p.position = attributes.position;
        p.normal = attributes.normal;
        p.texcoord = texgenFromPosition ? attributes.position : attributes.texcoord;
        bool gotUvMatrix = false;
        bool gotNormalUvMatrix = false;
        if (vs)
        {
            auto readUvPair = [&](int reg, pt::Float4& outU, pt::Float4& outV) -> bool
            {
                if (reg < 0)
                    return false;
                float rows[8]{};
                if (FAILED(Device(rd)->GetVertexShaderConstantF(static_cast<UINT>(reg), rows, 2)))
                    return false;
                const float lenU = rows[0] * rows[0] + rows[1] * rows[1];
                const float lenV = rows[4] * rows[4] + rows[5] * rows[5];
                if (!std::isfinite(lenU) || !std::isfinite(lenV) || lenU <= 1e-12f || lenV <= 1e-12f)
                    return false;
                outU = { rows[0], rows[1], rows[2], rows[3] };
                outV = { rows[4], rows[5], rows[6], rows[7] };
                return true;
            };
            gotUvMatrix = readUvPair(uvRegs.baseReg, p.texcoordU, p.texcoordV);
            gotNormalUvMatrix = readUvPair(uvRegs.normalReg, p.normalUvU, p.normalUvV);
        }
        if (!gotUvMatrix && p.texcoord.type == D3DDECLTYPE_SHORT2)
        {
            // Static mesh UVs use signed fixed point with eleven fractional bits.
            constexpr float unit = 1.0f / 2048.0f;
            p.texcoordU = { unit, 0, 0, 0 };
            p.texcoordV = { 0, unit, 0, 0 };
        }
        if (!gotNormalUvMatrix)
        {
            p.normalUvU = p.texcoordU;
            p.normalUvV = p.texcoordV;
        }

        if (!ReadStreams(p, rd) || !ReadIndices(p, rd, minIndex, numVertices))
            return;
        p.startIndex = start;
        p.primitiveCount = primitives;
        std::memcpy(&p.localToWorld, renderInterface + ri::LocalToWorld, sizeof(p.localToWorld));

        // A lit pass can rely on the depth prepass for punch-through. Its vertex declaration
        // can differ, so match the position and index range plus transform.
        if (maskPass)
        {
            s.depthMasks[MaterialRange(p)] = ComputeAlphaRef(alphaRefByte, alphaFunc);
            return;
        }

        if (!sensor)
        {
            pt::Material::Capture(p, renderInterface);
            const auto special = pt::Material::ActiveKind(renderInterface);
            const bool isSpecial = (special == pt::Material::Kind::Glass || special == pt::Material::Kind::Water || special == pt::Material::Kind::Reflection);
            const bool hasCube = HasEnvironmentCubemap(rd);
            if (!p.albedo && !hasCube && !isSpecial && !p.glow)
                return;
            // Only fixed-function / SM2 reflective shaders bind an environment cube outside stage 3; the SM3 path
            // reports its real EnvBrightness through pt::Material::Capture.
            if (hasCube && !p.sm3Material && p.envReflectivity < 0.01f)
                p.envReflectivity = !p.albedo ? 0.85f : 0.45f;
            // An unlit surface (a light tube, a bulb) shows its texture * PS c0 whatever lights it: that is its light
            IDirect3DPixelShader9* ps = nullptr;
            if (SUCCEEDED(Device(rd)->GetPixelShader(&ps)) && ps)
            {
                float c0[4]{};
                if (!mirrorSurface && pt::Raster::UnlitShader(ps) && SUCCEEDED(Device(rd)->GetPixelShaderConstantF(0, c0, 1)) &&
                    std::isfinite(c0[0] + c0[1] + c0[2]))
                {
                    p.unlit = true;
                    p.unlitColour = { std::max(c0[0], 0.0f), std::max(c0[1], 0.0f), std::max(c0[2], 0.0f) };
                    p.albedo = BaseTexture(rd);
                    p.tint = { 1, 1, 1, p.tint.w };
                    p.emissive = { 0, 0, 0 };
                    p.emissiveMap = p.normalMap = p.specularMap = p.heightMap = nullptr;
                    p.emissiveMaskScale = p.specularMaskScale = p.specularExponentScale = p.envReflectivity = p.wetness = 0.0f;
                    p.specularStrength = 0.0f;
                    p.mirror = false;
                }
                ps->Release();
            }
            if (p.materialHash == 0)
            {
                p.materialHash = FallbackMaterialHash(p.albedo, hasCube);
                if (p.materialName.empty())
                    p.materialName = !p.albedo && hasCube ? "CUBEMAP_MIRROR" : "TEX_MATERIAL";
            }
            if (p.heightMap)
                CaptureParallax(p, Device(rd));
            if (p.glow)
            {
                // An alpha-blended particle covers what is behind it: no light
                const bool blended = state(AlphaBlend) && !(state(SrcBlend) == D3DBLEND_ONE && state(DestBlend) == D3DBLEND_ZERO);
                if (blended && !isAdditivePass && !lightenBlend)
                    p.glow = false;
                else
                {
                    p.glowOnly = blended;
                    if (!p.glowTexture)
                        p.glowTexture = BaseTexture(rd);
                    // A particle's colour and fade are its vertices' (gathered with it: gather.hlsl NRM_WITH_COLOUR)
                    if (p.glowParticle && !p.palette && attributes.color.type != D3DDECLTYPE_UNUSED)
                        p.color = attributes.color;
                    LogGlowPass(p, renderInterface, rd, lightenBlend);
                }
                if (!p.glow)
                    p.glowParticle = p.glowSideFade = false;
            }
        }

        if (alphaTestCuts)
        {
            if (sensor)
                return; // the sensor lookup cannot supply the material's cutout mask
            p.blend = pt::Blend::Masked;
            p.alphaRef = std::max(p.alphaRef, ComputeAlphaRef(alphaRefByte, alphaFunc));
        }
        else if (!sensor && p.blend != pt::Blend::Masked && !s.depthMasks.empty())
        {
            auto mask = s.depthMasks.find(MaterialRange(p));
            if (mask != s.depthMasks.end())
            {
                p.blend = pt::Blend::Masked;
                p.alphaRef = mask->second;
            }
        }
        // The engine culls CW; a two-sided material is drawn twice, CCW first, and the second draw is dropped below
        p.twoSided = state(Cull) != D3DCULL_CW;
        if (isDecalBlend)
        {
            p.blend = pt::Blend::Decal;
            p.surfaceOffset = 0.3f;
        }
        if (texgenFromPosition)
            ++s.texgenDraws;
        DiagDrawPacket(p, uvRegs.baseReg, gotUvMatrix);

        IdentifyGeometry(p, rd, attributes.layoutHash);
        // A mesh an actor places (a swinging lamp, its bulb, a fan): it moves on with the actor while the game does not draw
        // it. A glowing one's actor is looked for; any other mesh follows an actor already found, or one of the level's
        // moving actors (pt_lights.cpp Movers).
        if (!sensor && !p.dynamic && !p.palette)
            p.actor = pt::Lights::ActorOf(p.localToWorld, p.unlit || p.glow, p.actorPose);
        // Geometry rebuilt every frame (particles, skinned characters) is only traced as the game draws it
        if (s.survey && (p.dynamic || p.palette))
            return;
        p.surveyed = s.survey;
        const int score = MaterialScore(p, isAdditivePass);

        // Deduplicate multi-pass draws by layout-independent instanceKey.
        // If a richer pass arrives later (e.g. DrawBasicSM3 with normals/height/env after an ambient pass),
        // upgrade the existing draw in-place rather than inserting duplicate coplanar geometry.
        if (!p.dynamic || p.palette)
        {
            auto it = s.seenDraws.find(p.instanceKey);
            if (it != s.seenDraws.end())
            {
                // A blended overlay pass of an already captured mesh never replaces its opaque surface
                if (isDecalBlend)
                    return;
                const auto& prev = pt::Capture::Current().draws[it->second.index];
                // A glow pass over what is there gives it its light, nothing else (emissive lighting)
                if (p.glowOnly)
                {
                    if (p.glow && !prev.glow)
                    {
                        auto upgraded = prev;
                        MergeGlow(upgraded, p);
                        pt::Capture::ReplaceDraw(it->second.index, upgraded);
                    }
                    return;
                }
                // A surface pass after a glow alone is the surface, with that light
                if (prev.glowOnly || score > it->second.score)
                {
                    // A two-sided material's second draw (the other winding) is culled: the surface stays two-sided
                    p.twoSided = p.twoSided || prev.twoSided;
                    if (prev.blend == pt::Blend::Masked && p.blend != pt::Blend::Masked)
                    {
                        p.blend = pt::Blend::Masked;
                        p.alphaRef = prev.alphaRef;
                    }
                    MergeGlow(p, prev);
                    pt::Capture::ReplaceDraw(it->second.index, p);
                    it->second.score = score;
                    if (p.dynamic)
                        pt::Backend::OnDynamicDraw(Device(rd), p, it->second.index);
                }
                else if ((p.blend == pt::Blend::Masked && prev.blend != pt::Blend::Masked) || (p.glow && !prev.glow))
                {
                    auto upgraded = prev;
                    if (p.blend == pt::Blend::Masked && prev.blend != pt::Blend::Masked)
                    {
                        upgraded.blend = pt::Blend::Masked;
                        upgraded.alphaRef = p.alphaRef;
                    }
                    MergeGlow(upgraded, p);
                    pt::Capture::ReplaceDraw(it->second.index, upgraded);
                }
                return;
            }
        }
        // Every lit object gets a base pass before its additive light passes. A draw whose first appearance is
        // additive has no base: light cones, glow cards, fog sheets. Tracing those as solid surfaces turns them into
        // lit blobs, and the game still draws them itself.
        // A glow or particle material's pass is light (emissive lighting): taken, as a light no ray meets (glowOnly)
        if (isAdditivePass && !p.palette && !p.glow)
        {
            ++s.rejectAdditive;
            return;
        }
        if (isDecalBlend)
            ++s.decalDraws;

        // A glow drawn after the composite (particles): the next frame's, as glass is (CaptureTranslucentDraw)
        if (p.glow && s.composited && !s.survey)
        {
            const auto index = static_cast<uint32_t>(s.nextTranslucentDraws.size());
            pt::Capture::Carry(p);
            s.nextTranslucentDraws.push_back(p);
            if (p.dynamic)
                pt::Backend::OnDynamicDraw(Device(rd), p, index, pt::Capture::Current().index + 1);
            return;
        }

        pt::Capture::AddDraw(p);
        const uint32_t drawIndex = static_cast<uint32_t>(pt::Capture::Current().draws.size() - 1);
        if (!p.dynamic || p.palette)
            s.seenDraws.emplace(p.instanceKey, SeenDraw{ drawIndex, score });
        s.dirty = true;
        if (p.dynamic)
            pt::Backend::OnDynamicDraw(Device(rd), p, drawIndex);
    }


    // The mean vertex colour of a draw's vertices (rgb, alpha), read once per vertex range. Glass keeps its opacity in
    // the vertex alpha as much as in its texture (the lighthouse's DXT1 panes: alpha is all vertex alpha), and its
    // baked lighting in the colour. (1, 1, 1, 1) when the draw has no colour stream or it cannot be read.
    pt::Float4 MeanVertexColour(const pt::DrawPacket& p, const pt::Attribute& color)
    {
        const pt::Float4 white{ 1, 1, 1, 1 };
        if (color.type == D3DDECLTYPE_UNUSED || color.stream >= pt::MaxStreams || !p.streams[color.stream].buffer)
            return white;
        const auto& stream = p.streams[color.stream];
        uint32_t first = 0, count = 0;
        if (p.indexBuffer)
        {
            first = static_cast<uint32_t>(std::max(p.baseVertex, 0)) + p.minIndex;
            count = p.numVertices;
        }
        else
        {
            first = p.startIndex;
            count = p.primitive == D3DPT_TRIANGLELIST ? p.primitiveCount * 3 : p.primitiveCount + 2;
        }
        if (count == 0 || stream.stride == 0)
            return white;

        static std::unordered_map<uint64_t, pt::Float4> cache;
        const uint64_t ids[]{ reinterpret_cast<uintptr_t>(stream.buffer), first, count, stream.stride, color.offset, static_cast<uint64_t>(color.type) };
        const uint64_t key = Hash(ids, sizeof(ids));
        if (auto it = cache.find(key); it != cache.end())
            return it->second;

        pt::Float4 mean = white;
        void* data = nullptr;
        const UINT bytes = count * stream.stride;
        if (SUCCEEDED(stream.buffer->Lock(stream.offset + first * stream.stride, bytes, &data, D3DLOCK_READONLY)) && data)
        {
            double sum[4]{};
            uint32_t n = 0;
            for (uint32_t v = 0; v < count; ++v)
            {
                const auto* e = static_cast<const uint8_t*>(data) + v * stream.stride + color.offset;
                float c[4];
                if (color.type == D3DDECLTYPE_D3DCOLOR)   // B, G, R, A bytes
                {
                    c[0] = e[2] / 255.0f; c[1] = e[1] / 255.0f; c[2] = e[0] / 255.0f; c[3] = e[3] / 255.0f;
                }
                else if (color.type == D3DDECLTYPE_UBYTE4N)
                {
                    c[0] = e[0] / 255.0f; c[1] = e[1] / 255.0f; c[2] = e[2] / 255.0f; c[3] = e[3] / 255.0f;
                }
                else if (color.type == D3DDECLTYPE_FLOAT4)
                    std::memcpy(c, e, sizeof(c));
                else
                    break;
                for (int k = 0; k < 4; ++k)
                    sum[k] += c[k];
                ++n;
            }
            stream.buffer->Unlock();
            if (n)
                mean = { float(sum[0] / n), float(sum[1] / n), float(sum[2] / n), float(sum[3] / n) };
        }
        if (cache.size() > 4096)
            cache.clear();
        cache.emplace(key, mean);
        return mean;
    }

    // What one of the game's passes over a glass surface tells of its look. SCCT draws glass as an alpha blended base pass
    // (vs_1_1 + ps_1_1: colour = 4 * texture * vertex lighting, alpha = texture.a * vertex alpha * c29.w, the lighting
    // times the material colour VS c29), then adds its environment cubemap pass (pt_raster.cpp: cubemap * VS c20 * mask,
    // times sat((1 - N.V)^5 * PS c1.z + c1.w) when PS b2). It never refracts.
    struct GlassPass
    {
        bool base = false, environment = false;
        float colour[4]{};        // base: VS c29; environment: VS c20
        pt::Float4 vertex{ 1, 1, 1, 1 };   // base: the mean vertex colour (baked lighting, opacity in alpha)
        // base: the vertex colour, traced per vertex instead of its mean, when the pass's vertex shader reads it
        pt::Attribute color;
        IDirect3DVertexBuffer9* colourBuffer = nullptr;
        // base: its lighting as the game set it, when its shader is the vs_1_1 glass one: the ambient c28, its four
        // lights (pt_scene.hpp GlassVertexLights; positions here in the object's space) and whether any of them is lit
        bool lightsKnown = false, lit = false;
        float ambient[4]{};
        float lightPosition[4][4]{};   // c20..c23
        float lightColour[4][4]{};     // c24..c27
        float falloff[4]{};            // c4
        float shape[4]{};              // c1.x * c7.w (the distance scale), c5.x, c5.y, c0.x
        // environment: its normal map's UV transform (it scrolls the ripples of the reflection)
        bool normalUvKnown = false, normalUvFromPosition = false;
        pt::Float4 normalUvU{}, normalUvV{};
        // environment: its normal map (s0) when the game renders it every frame, the material having none of its own
        // (puddles: a 64x64 ripple target)
        IDirect3DBaseTexture9* renderedNormal = nullptr;
        float constants[4]{};     // environment: PS c1 (mask scale, bias, Fresnel scale, bias)
        float vertexMask[4]{};    // environment: VS c123 (z, w: the mask's scale and bias when PS b1)
        BOOL flags[3]{};          // environment: PS b0..b2

        void Apply(pt::DrawPacket& p) const
        {
            auto unit = [](float v) { return std::isfinite(v) ? std::clamp(v, 0.0f, 1.0f) : 0.0f; };
            // Opacity: texture alpha (SampleAlbedo) * vertex alpha * c29.w
            if (base)
                p.tint = { unit(colour[0]), unit(colour[1]), unit(colour[2]), unit(colour[3]) * unit(vertex.w) };
            if (base && lightsKnown)
            {
                auto positive = [](float v) { return std::isfinite(v) ? std::max(v, 0.0f) : 0.0f; };
                auto finite = [](float v) { return std::isfinite(v) ? v : 0.0f; };
                p.glassAmbient = { positive(ambient[0]), positive(ambient[1]), positive(ambient[2]) };
                // Into world space by the object's transform (row vectors); its distances by its scale
                const auto& m = p.localToWorld.m;
                pt::GlassVertexLights& l = p.glassLights;
                for (int k = 0; k < 4; k++)
                {
                    const float* q = lightPosition[k];
                    l.position[k] = { finite(q[0] * m[0][0] + q[1] * m[1][0] + q[2] * m[2][0] + m[3][0]),
                                      finite(q[0] * m[0][1] + q[1] * m[1][1] + q[2] * m[2][1] + m[3][1]),
                                      finite(q[0] * m[0][2] + q[1] * m[1][2] + q[2] * m[2][2] + m[3][2]), finite(q[3]) };
                    l.colour[k] = { positive(lightColour[k][0]), positive(lightColour[k][1]), positive(lightColour[k][2]), 0.0f };
                }
                const float scale = std::sqrt(m[0][0] * m[0][0] + m[0][1] * m[0][1] + m[0][2] * m[0][2]);
                l.falloff = { finite(falloff[0]), finite(falloff[1]), finite(falloff[2]), finite(falloff[3]) };
                l.shape = { scale > 1e-6f ? finite(shape[0] / scale) : 0.0f, finite(shape[1]), finite(shape[2]), finite(shape[3]) };
                p.glassLighting = lit ? pt::GlassLighting::GameLit : pt::GlassLighting::GameUnlit;
            }
            // Its own geometry: gathered with the colour (pt_backend_scene.cpp RecordGather)
            if (base && color.type != D3DDECLTYPE_UNUSED && p.color.type == D3DDECLTYPE_UNUSED &&
                p.streams[color.stream].buffer == colourBuffer)
            {
                p.color = color;
                constexpr uint64_t withColour = 0xC0105u;
                p.geometryKey = Hash(&withColour, sizeof(withColour), p.geometryKey);
            }
            if (environment)
            {
                p.environmentPasses |= renderedNormal ? 2u : 1u;
                p.specularColor = { unit(colour[0]), unit(colour[1]), unit(colour[2]) };
                p.envFresnel = flags[2] ? pt::Float4{ constants[2], constants[3], 0, 0 } : pt::Float4{ 0, 1, 0, 0 };
                // Its mask: sat(texture.a * VS c123.z + c123.w) with b1, else sat(texture.b * PS c1.x + c1.y), the glass's
                // base texture (s2). Glass has no specular mask of its own, so it travels in those fields.
                auto finite = [](float v) { return std::isfinite(v) ? v : 0.0f; };
                p.specularMaskScale = finite(flags[1] ? vertexMask[2] : constants[0]);
                p.specularExponentScale = finite(flags[1] ? vertexMask[3] : constants[1]);
                p.specularChannel = flags[1] ? 3u : 2u;
                // A surface the game gives a rendered normal map in one of its environment passes (a puddle: the
                // material's own pass, then the ripples') keeps that pass's UV, whichever pass comes last
                if (normalUvKnown && (renderedNormal || !p.normalMapRendered))
                {
                    p.normalUvU = normalUvU;
                    p.normalUvV = normalUvV;
                    p.normalUvFromPosition = normalUvFromPosition;
                    if (renderedNormal)
                    {
                        p.normalMap = renderedNormal;
                        p.normalMapRendered = true;
                    }
                }
            }
        }
    };

    DWORD ShaderVersion(IDirect3DVertexShader9* shader);

    GlassPass ReadGlassPass(IDirect3DDevice9* device, bool alphaBlend, uint32_t srcBlend, uint32_t destBlend)
    {
        GlassPass pass;
        if (alphaBlend && srcBlend == D3DBLEND_SRCALPHA && destBlend == D3DBLEND_INVSRCALPHA)
        {
            pass.base = SUCCEEDED(device->GetVertexShaderConstantF(29, pass.colour, 1));
            // Its vs_1_1 shaders' lighting: four point lights at c20..c23 coloured c24..c27, their falloff c4 and the
            // ambient c28 (pt_scene.hpp GlassVertexLights). All four black: the game lights this glass with nothing (the
            // lighthouse beach's waves)
            IDirect3DVertexShader9* vs = nullptr;
            if (pass.base && SUCCEEDED(device->GetVertexShader(&vs)) && vs)
            {
                float c0[4]{}, c1[4]{}, c5[4]{}, c7[4]{};
                if (ShaderVersion(vs) == D3DVS_VERSION(1, 1) &&
                    SUCCEEDED(device->GetVertexShaderConstantF(20, &pass.lightPosition[0][0], 4)) &&
                    SUCCEEDED(device->GetVertexShaderConstantF(24, &pass.lightColour[0][0], 4)) &&
                    SUCCEEDED(device->GetVertexShaderConstantF(28, pass.ambient, 1)) &&
                    SUCCEEDED(device->GetVertexShaderConstantF(4, pass.falloff, 1)) &&
                    SUCCEEDED(device->GetVertexShaderConstantF(0, c0, 1)) &&
                    SUCCEEDED(device->GetVertexShaderConstantF(1, c1, 1)) &&
                    SUCCEEDED(device->GetVertexShaderConstantF(5, c5, 1)) &&
                    SUCCEEDED(device->GetVertexShaderConstantF(7, c7, 1)))
                {
                    pass.lightsKnown = true;
                    for (const auto& light : pass.lightColour)
                        pass.lit |= light[0] != 0.0f || light[1] != 0.0f || light[2] != 0.0f;
                    pass.shape[0] = c1[0] * c7[3];
                    pass.shape[1] = c5[0];
                    pass.shape[2] = c5[1];
                    pass.shape[3] = c0[0];
                }
                vs->Release();
            }
        }
        else if (alphaBlend && srcBlend == D3DBLEND_ONE && destBlend == D3DBLEND_ONE)
        {
            IDirect3DPixelShader9* ps = nullptr;
            if (SUCCEEDED(device->GetPixelShader(&ps)) && ps)
            {
                pass.environment = pt::Raster::EnvironmentShader(ps) &&
                    SUCCEEDED(device->GetVertexShaderConstantF(20, pass.colour, 1)) &&
                    SUCCEEDED(device->GetVertexShaderConstantF(123, pass.vertexMask, 1)) &&
                    SUCCEEDED(device->GetPixelShaderConstantF(1, pass.constants, 1)) &&
                    SUCCEEDED(device->GetPixelShaderConstantB(0, pass.flags, 3));
                ps->Release();
            }
            // Its normal map's UV (o0.zw): rows cN, cN+1 times (texcoord * c22.w + position * c22.z, 1) (retail-vs3.asm
            // 0x11120588). Its own, scrolling where the base pass's texture stands still (the lighthouse's OceanWave), or laid
            // over the object's position (WaterBrown_LGH's ripples, c22.z 0.01). Taken when only one of the two is in.
            IDirect3DVertexShader9* vs = nullptr;
            if (pass.environment && SUCCEEDED(device->GetVertexShader(&vs)) && vs)
            {
                const int reg = UvTransformRegisters(vs).packedNormalReg;
                float mix[4]{}, rows[8]{};
                if (reg >= 0 && SUCCEEDED(device->GetVertexShaderConstantF(22, mix, 1)) && (mix[2] == 0.0f) != (mix[3] == 0.0f) &&
                    SUCCEEDED(device->GetVertexShaderConstantF(static_cast<UINT>(reg), rows, 2)))
                {
                    const bool fromPosition = mix[2] != 0.0f;
                    const float scale = fromPosition ? mix[2] : mix[3];
                    bool finite = std::isfinite(scale);
                    for (float v : rows)
                        finite &= std::isfinite(v);
                    // A texcoord has two components, a position three
                    const float lenU = rows[0] * rows[0] + rows[1] * rows[1] + (fromPosition ? rows[2] * rows[2] : 0.0f);
                    const float lenV = rows[4] * rows[4] + rows[5] * rows[5] + (fromPosition ? rows[6] * rows[6] : 0.0f);
                    if (finite && lenU > 1e-12f && lenV > 1e-12f)
                    {
                        pass.normalUvKnown = true;
                        pass.normalUvFromPosition = fromPosition;
                        pass.normalUvU = { rows[0] * scale, rows[1] * scale, rows[2] * scale, rows[3] };
                        pass.normalUvV = { rows[4] * scale, rows[5] * scale, rows[6] * scale, rows[7] };
                    }
                }
                vs->Release();
            }
            // Its normal map, s0 at o0.zw (retail-ps3.asm 0x1112d158): a texture the game renders into each frame stands for
            // ripples the material has no texture of (WaterBrown_LGH: 64x64). The game keeps it bound for the draw.
            IDirect3DBaseTexture9* normal = nullptr;
            if (pass.normalUvKnown && SUCCEEDED(device->GetTexture(0, &normal)) && normal)
            {
                D3DSURFACE_DESC level{};
                if (normal->GetType() == D3DRTYPE_TEXTURE &&
                    SUCCEEDED(static_cast<IDirect3DTexture9*>(normal)->GetLevelDesc(0, &level)) &&
                    (level.Usage & D3DUSAGE_RENDERTARGET) != 0)
                    pass.renderedNormal = normal;
                normal->Release();
            }
        }
        return pass;
    }

    // Captures SCX_glass_material (bottles, windows), SCX_water_material (pools, puddles), and SCX_reflection_material
    // AFTER shDraw/shDrawIndexed has flushed UD3DRenderDevice's stream/index/declaration mirrors.
    void CaptureTranslucentDraw(const uint8_t* renderInterface, int engineType, uint32_t start, uint32_t primitives,
                                uint32_t minIndex, uint32_t numVertices)
    {
        const pt::Timing::Span span(pt::Timing::Cpu_Capture);
        if (pt::UsesSensorMaterials(pt::Capture::Current().camera.vision) || pt::Material::MenuDraw(renderInterface))
            return;

        const auto matKind = pt::Material::ActiveKind(renderInterface);
        auto rd = RenderDevice(renderInterface);
        auto state = [rd](State i) { return Read<uint32_t>(rd, dev::States + 4 * i); };
        if (matKind != pt::Material::Kind::Glass && matKind != pt::Material::Kind::Water && matKind != pt::Material::Kind::Reflection)
            return;

        if ((state(ColorWrite) & 7) != 7)
            return;

        pt::DrawPacket p;
        p.primitive = static_cast<D3DPRIMITIVETYPE>(s.primitives[engineType]);
        if (p.primitive != D3DPT_TRIANGLELIST && p.primitive != D3DPT_TRIANGLESTRIP && p.primitive != D3DPT_TRIANGLEFAN)
            return;

        auto declaration = Read<IDirect3DVertexDeclaration9*>(rd, dev::Declaration);
        if (!declaration)
            return;
        const auto& attributes = Describe(declaration);
        if (attributes.position.type == D3DDECLTYPE_UNUSED)
            return;
        if (attributes.skinned && !BindSkin(p, attributes, renderInterface, rd))
            return;
        p.position = attributes.position;
        p.normal = attributes.normal;
        p.texcoord = attributes.texcoord;

        bool gotUvMatrix = false;
        bool gotNormalUvMatrix = false;
        if (auto vs = Read<IDirect3DVertexShader9*>(rd, dev::VertexShader))
        {
            const auto uvRegs = UvTransformRegisters(vs);
            auto readUvPair = [&](int reg, pt::Float4& outU, pt::Float4& outV) -> bool
            {
                if (reg < 0)
                    return false;
                float rows[8]{};
                if (FAILED(Device(rd)->GetVertexShaderConstantF(static_cast<UINT>(reg), rows, 2)))
                    return false;
                const float lenU = rows[0] * rows[0] + rows[1] * rows[1];
                const float lenV = rows[4] * rows[4] + rows[5] * rows[5];
                if (!std::isfinite(lenU) || !std::isfinite(lenV) || lenU <= 1e-12f || lenV <= 1e-12f)
                    return false;
                outU = { rows[0], rows[1], rows[2], rows[3] };
                outV = { rows[4], rows[5], rows[6], rows[7] };
                return true;
            };
            gotUvMatrix = readUvPair(uvRegs.baseReg, p.texcoordU, p.texcoordV);
            gotNormalUvMatrix = readUvPair(uvRegs.normalReg, p.normalUvU, p.normalUvV);
        }
        if (!gotUvMatrix && p.texcoord.type == D3DDECLTYPE_SHORT2)
        {
            constexpr float unit = 1.0f / 2048.0f;
            p.texcoordU = { unit, 0, 0, 0 };
            p.texcoordV = { 0, unit, 0, 0 };
        }
        if (!gotNormalUvMatrix)
        {
            p.normalUvU = p.texcoordU;
            p.normalUvV = p.texcoordV;
        }

        if (!ReadStreams(p, rd) || !ReadIndices(p, rd, minIndex, numVertices))
            return;
        p.startIndex = start;
        p.primitiveCount = primitives;
        std::memcpy(&p.localToWorld, renderInterface + ri::LocalToWorld, sizeof(p.localToWorld));
        // The ocean grid: placed by its vertex shader's constants, which differ piece by piece and move with the camera, so
        // it is gathered as they are at each draw (dynamic) and its keys carry them
        if (p.position.type == D3DDECLTYPE_SHORT2)
        {
            auto vs = Read<IDirect3DVertexShader9*>(rd, dev::VertexShader);
            const GridRegs regs = OceanGrid(vs);
            if (regs.Valid())
            {
                const UINT at[3]{ static_cast<UINT>(regs.x), static_cast<UINT>(regs.y), static_cast<UINT>(regs.clamp) };
                bool read = true;
                for (int r = 0; r < 3; ++r)
                    read = read && SUCCEEDED(Device(rd)->GetVertexShaderConstantF(at[r], &p.gridRows[r].x, 1));
                if (!read)
                    return;
                p.grid = true;
                p.dynamic = true;
            }
        }

        // Do NOT read BaseTexture(rd) here: stage 0 often holds a stale texture from the previous
        // camera-sorted draw, causing water/glass to flicker between random textures as the camera moves.
        // pt::Material::Capture() populates draw.albedo exclusively from the material's own Base texture.
        p.albedo = nullptr;
        p.blend = (matKind == pt::Material::Kind::Reflection) ? pt::Blend::Opaque : pt::Blend::Translucent;
        p.tint = { 0.85f, 0.90f, 0.92f, 0.25f };
        p.envReflectivity = 0.72f;
        p.specularStrength = 0.88f;
        p.specularExponent = 148.0f;
        p.materialType = 2;
        pt::Material::Capture(p, renderInterface);
        if (matKind != pt::Material::Kind::Reflection)
            p.blend = pt::Blend::Translucent;
        if (p.materialHash == 0)
        {
            p.materialHash = FallbackMaterialHash(p.albedo, true);
            if (p.materialName.empty())
                p.materialName = (matKind == pt::Material::Kind::Water) ? "SCX_WATER" : "SCX_GLASS";
        }
        p.twoSided = state(Cull) != D3DCULL_CW;
        IdentifyGeometry(p, rd, attributes.layoutHash);
        if (p.grid)
        {
            p.geometryKey = Hash(p.gridRows, sizeof(p.gridRows), p.geometryKey);
            p.instanceKey = Hash(p.gridRows, sizeof(p.gridRows), p.instanceKey);
        }

        // Each glass material the game layers over one surface is a surface of its own (the lighthouse beach: two wave
        // textures over one mesh, two foam ones over another), composited in the game's drawing order (pt_backend_scene.cpp)
        if (matKind == pt::Material::Kind::Glass)
        {
            p.layerGroup = p.instanceKey;
            p.instanceKey = Hash(&p.materialHash, sizeof(p.materialHash), p.instanceKey);
        }

        GlassPass pass = matKind == pt::Material::Kind::Glass ? ReadGlassPass(Device(rd), state(AlphaBlend) != 0,
            state(SrcBlend), state(DestBlend)) : GlassPass{};
        // The survey's render sets no lights: only the game's own view tells how it lights the glass
        if (s.survey)
            pass.lightsKnown = pass.lit = false;
        if (pass.base)
        {
            const auto colourType = attributes.color.type;
            if (!p.palette && (colourType == D3DDECLTYPE_D3DCOLOR || colourType == D3DDECLTYPE_UBYTE4N) &&
                attributes.color.stream < pt::MaxStreams && p.streams[attributes.color.stream].buffer &&
                ReadsVertexColour(Read<IDirect3DVertexShader9*>(rd, dev::VertexShader)))
            {
                pass.color = attributes.color;
                pass.colourBuffer = p.streams[attributes.color.stream].buffer;
            }
            else
                pass.vertex = MeanVertexColour(p, attributes.color);
        }
        // What the game's passes gave each glass material, once a level
        if ((pass.base || pass.environment) && s.loggedGlass.size() < 64 &&
            s.loggedGlass.insert(p.materialHash ^ (pass.base ? 1u : 2u)).second)
        {
            if (pass.base && pass.color.type != D3DDECLTYPE_UNUSED)
                spdlog::info("PtCapture: glass {} base: colour {:.3f} {:.3f} {:.3f} opacity {:.3f}, vertex colour per vertex, {}, ambient {:.3f} {:.3f} {:.3f}, water level {:.3f}",
                    p.materialName, pass.colour[0], pass.colour[1], pass.colour[2], pass.colour[3],
                    !pass.lightsKnown ? "lights unknown" : pass.lit ? "lit" : "unlit", pass.ambient[0], pass.ambient[1], pass.ambient[2], p.wetness);
            else if (pass.base)
                spdlog::info("PtCapture: glass {} base: colour {:.3f} {:.3f} {:.3f} opacity {:.3f}, vertex colour {:.3f} {:.3f} {:.3f} alpha {:.3f}, {}, ambient {:.3f} {:.3f} {:.3f}, water level {:.3f}",
                    p.materialName, pass.colour[0], pass.colour[1], pass.colour[2], pass.colour[3], pass.vertex.x, pass.vertex.y,
                    pass.vertex.z, pass.vertex.w, !pass.lightsKnown ? "lights unknown" : pass.lit ? "lit" : "unlit",
                    pass.ambient[0], pass.ambient[1], pass.ambient[2], p.wetness);
            else
                spdlog::info("PtCapture: glass {} environment: colour {:.3f} {:.3f} {:.3f}, b0-2 {}{}{}, PS c1 {:.3f} {:.3f} {:.3f} {:.3f}, VS c123 {:.3f} {:.3f} {:.3f} {:.3f}",
                    p.materialName, pass.colour[0], pass.colour[1], pass.colour[2], pass.flags[0] ? 1 : 0, pass.flags[1] ? 1 : 0,
                    pass.flags[2] ? 1 : 0, pass.constants[0], pass.constants[1], pass.constants[2], pass.constants[3],
                    pass.vertexMask[0], pass.vertexMask[1], pass.vertexMask[2], pass.vertexMask[3]);
        }

        // One packet per surface, its passes merged into it
        if (s.survey)
        {
            if (p.dynamic || p.palette)
                return;
            p.surveyed = true;
            const auto [it, added] = s.surveyTranslucentIndex.try_emplace(p.instanceKey, static_cast<uint32_t>(s.surveyTranslucent.size()));
            if (added)
            {
                p.layerOrder = it->second;
                s.surveyTranslucent.push_back(std::move(p));
            }
            pass.Apply(s.surveyTranslucent[it->second]);
            return;
        }
        const auto [it, added] = s.seenTranslucentThisFrame.try_emplace(p.instanceKey, static_cast<uint32_t>(s.nextTranslucentDraws.size()));
        if (added)
        {
            p.layerOrder = it->second;
            pass.Apply(p);
            pt::Capture::Carry(p);
            s.nextTranslucentDraws.push_back(p);
            if (p.dynamic)
                pt::Backend::OnDynamicDraw(Device(rd), p, it->second, pt::Capture::Current().index + 1);
        }
        else
        {
            pass.Apply(s.nextTranslucentDraws[it->second]);
            pt::Capture::Carry(s.nextTranslucentDraws[it->second]);
        }
    }

    // Repeats an opaque-pass draw of the main view into the raster layers (pt_raster.cpp)
    void RedrawRaster(const uint8_t* self, int type, pt::Raster::Draw draw)
    {
        const auto vision = pt::Capture::Current().camera.vision;
        if (!s.opaque || (vision != pt::VisionMode::Normal && vision != pt::VisionMode::Night))
            return;
        const pt::Timing::Span span(pt::Timing::Cpu_Raster);
        auto rd = RenderDevice(self);
        auto state = [rd](State i) { return Read<uint32_t>(rd, dev::States + 4 * i); };
        const uint32_t alphaFunc = state(AlphaFunc);
        draw.colourWrite = state(ColorWrite);
        draw.alphaBlend = state(AlphaBlend) != 0;
        draw.srcBlend = state(SrcBlend);
        draw.destBlend = state(DestBlend);
        draw.alphaTest = state(AlphaTest) &&
            ((alphaFunc == D3DCMP_GREATEREQUAL && (state(AlphaRef) & 0xFF) > 0) || alphaFunc == D3DCMP_GREATER);
        draw.depthWrite = state(DepthWrite) != 0;
        draw.primitive = static_cast<D3DPRIMITIVETYPE>(s.primitives[type]);
        draw.baseVertex = draw.indexed ? Read<int32_t>(rd, dev::BaseVertex) : 0;
        const uint32_t range[]{ draw.indexed, draw.start, draw.count, static_cast<uint32_t>(draw.baseVertex), draw.minIndex };
        const void* buffers[]{ Read<void*>(rd, dev::Indices), Read<void*>(rd, dev::Streams) };
        draw.geometryKey = Hash(buffers, sizeof(buffers), Hash(range, sizeof(range), Hash(self + ri::LocalToWorld, sizeof(pt::Float4x4))));
        draw.instanceKey = RedrawInstanceKey(self, rd, draw);
        std::memcpy(draw.localToWorld, self + ri::LocalToWorld, sizeof(draw.localToWorld));
        draw.declaration = Read<IDirect3DVertexDeclaration9*>(rd, dev::Declaration);
        const auto streams = std::min<uint32_t>(Read<uint32_t>(rd, dev::StreamCount), pt::Raster::Draw::Streams);
        for (uint32_t i = 0; i < streams; ++i)
        {
            draw.streams[i] = Read<IDirect3DVertexBuffer9*>(rd, dev::Streams + 8 * i);
            draw.strides[i] = Read<uint32_t>(rd, dev::Streams + 8 * i + 4);
        }
        draw.indices = Read<IDirect3DIndexBuffer9*>(rd, dev::Indices);
        pt::Raster::OnDraw(Device(rd), draw);
    }

    bool LitWorldDraw(IDirect3DDevice9* device)
    {
        IDirect3DPixelShader9* ps = nullptr;
        if (FAILED(device->GetPixelShader(&ps)) || !ps)
            return false;
        const bool world = pt::Raster::LitWorldShader(ps);
        ps->Release();
        return world;
    }

    // The game's parallax for the material, as its lit world shaders do it (b15): the height map's green channel h shifts
    // the texture coordinates by (h * c4.x - c4.y) * normalize(view * c4.zzw).xy. The draws that do not set it (the
    // survey's) take what the material's last lit draw had.
    void CaptureParallax(pt::DrawPacket& p, IDirect3DDevice9* device)
    {
        static std::unordered_map<uint64_t, pt::Float4> known;
        BOOL on = FALSE;
        float c4[4]{};
        if (LitWorldDraw(device) && SUCCEEDED(device->GetPixelShaderConstantB(15, &on, 1)) && on &&
            SUCCEEDED(device->GetPixelShaderConstantF(4, c4, 1)) && std::isfinite(c4[0] + c4[1] + c4[2] + c4[3]) && c4[3] > 1e-6f)
        {
            const pt::Float4 parallax{ c4[0], c4[1], c4[2], c4[3] };
            const auto [it, fresh] = known.insert_or_assign(p.materialHash, parallax);
            if (fresh)
                spdlog::info("PtCapture: parallax of {}: offset = (h * {:.4f} - {:.4f}) * normalize(view * ({:.3f}, {:.3f}, {:.3f})).xy",
                    p.materialName, c4[0], c4[1], c4[2], c4[2], c4[3]);
            p.parallax = parallax;
        }
        else if (const auto it = known.find(p.materialHash); it != known.end())
            p.parallax = it->second;
    }

    // Projected spot lights of the lit world shader (b4..b6): the texture on s5..s7 and the projection the vertex
    // shader computes from c103..c117, five registers per light (position, u, v, distance, w) in object space.
    void CaptureCookies(const uint8_t* self)
    {
        const pt::Timing::Span span(pt::Timing::Cpu_Cookies);
        constexpr UINT FirstSpot = 4, FirstSampler = 5, FirstRegister = 103, Spots = 3, RegistersPerSpot = 5;
        auto* device = Device(RenderDevice(self));
        BOOL spots[Spots]{};
        if (!LitWorldDraw(device) || FAILED(device->GetPixelShaderConstantB(FirstSpot, spots, Spots)) || !(spots[0] || spots[1] || spots[2]))
            return;
        pt::Float4 c[Spots * RegistersPerSpot];
        pt::Float4x4 toWorld, toObject;
        std::memcpy(&toWorld, self + ri::LocalToWorld, sizeof(toWorld));
        if (FAILED(device->GetVertexShaderConstantF(FirstRegister, &c[0].x, Spots * RegistersPerSpot)) ||
            !pt::InverseAffine(toWorld, toObject))
            return;
        for (UINT k = 0; k < Spots; ++k)
        {
            IDirect3DBaseTexture9* texture = nullptr;
            if (!spots[k] || FAILED(device->GetTexture(FirstSampler + k, &texture)) || !texture)
                continue;
            D3DSURFACE_DESC desc{};
            // A render target would be stale by the time the tracer copies it
            const bool usable = texture->GetType() == D3DRTYPE_TEXTURE &&
                SUCCEEDED(static_cast<IDirect3DTexture9*>(texture)->GetLevelDesc(0, &desc)) && !(desc.Usage & D3DUSAGE_RENDERTARGET);
            if (usable)
            {
                const pt::Float4* r = c + k * RegistersPerSpot;
                const auto& m = toWorld.m;
                pt::SpotCookie cookie;
                cookie.position = { r[0].x * m[0][0] + r[0].y * m[1][0] + r[0].z * m[2][0] + m[3][0],
                                    r[0].x * m[0][1] + r[0].y * m[1][1] + r[0].z * m[2][1] + m[3][1],
                                    r[0].x * m[0][2] + r[0].y * m[1][2] + r[0].z * m[2][2] + m[3][2] };
                cookie.texture = texture;
                cookie.u = pt::Pullback(toObject, r[1]);
                cookie.v = pt::Pullback(toObject, r[2]);
                cookie.w = pt::Pullback(toObject, r[4]);
                {
                    static const std::string want = [] {
                        char b[128]{};
                        const DWORD n = GetEnvironmentVariableA("PT_DIAG_COOKIE", b, sizeof(b));
                        return n > 0 && n < sizeof(b) ? std::string(b, n) : std::string{};
                    }();
                    static int left = 40;
                    float px = 0, py = 0, pz = 0;
                    if (!want.empty() && left > 0 && std::sscanf(want.c_str(), "%f %f %f", &px, &py, &pz) == 3 &&
                        (cookie.position.x - px) * (cookie.position.x - px) + (cookie.position.y - py) * (cookie.position.y - py) < 1e6f)
                    {
                        --left;
                        DWORD au = 0, av = 0, border = 0, minf = 0;
                        device->GetSamplerState(FirstSampler + k, D3DSAMP_ADDRESSU, &au);
                        device->GetSamplerState(FirstSampler + k, D3DSAMP_ADDRESSV, &av);
                        device->GetSamplerState(FirstSampler + k, D3DSAMP_BORDERCOLOR, &border);
                        device->GetSamplerState(FirstSampler + k, D3DSAMP_MINFILTER, &minf);
                        const auto dot = [&](const pt::Float4& row) { return row.x * px + row.y * py + row.z * pz + row.w; };
                        const float w = dot(cookie.w);
                        spdlog::info("COOKIEDIAG spot {} at {:.0f} {:.0f} {:.0f}: texture {}x{} format {}, address {} {}, border {:08x}, "
                            "min {}; at {:.0f} {:.0f} {:.0f}: uv {:.3f} {:.3f} w {:.3f}", k, cookie.position.x, cookie.position.y,
                            cookie.position.z, desc.Width, desc.Height, static_cast<int>(desc.Format), au, av, border, minf, px, py, pz,
                            dot(cookie.u) / w, dot(cookie.v) / w, w);
                    }
                }
                pt::Capture::AddCookie(cookie);
            }
            texture->Release();
        }
    }

    // Glass or water the main view draws outside its opaque and translucent lists (the lighthouse's Ocean_LGH, its sea): taken
    // as the translucent list's, traced and its own draw left out, so the fog and the light lie on it as on the rest
    bool LooseTranslucent(const uint8_t* self)
    {
        if (!s.main || s.depth != 1 || s.opaque || s.translucent || self != s.renderInterface)
            return false;
        const auto kind = pt::Material::ActiveKind(self);
        return kind == pt::Material::Kind::Glass || kind == pt::Material::Kind::Water;
    }

    bool ShouldSuppressTranslucentDraw(const uint8_t* self)
    {
        if (pt::Capture::GameDrawsTranslucency() || !s.main || s.depth != 1 || !(s.translucent || LooseTranslucent(self)) ||
            self != s.renderInterface)
            return false;
        if (pt::UsesSensorMaterials(pt::Capture::Current().camera.vision))
            return false;
        const auto kind = pt::Material::ActiveKind(self);
        return (kind == pt::Material::Kind::Glass || kind == pt::Material::Kind::Water || kind == pt::Material::Kind::Reflection) &&
               !s.tracedTranslucentKeys.empty();
    }

    // Diagnostics, set in the environment. The game's translucent list draws over the composite: its sprites, smoke and
    // light beams lie on the traced image (and on the debug views).
    //   PT_DIAG_NOSPRITES=1  the game's draws in that list other than glass and water write nothing
    //   PT_DIAG=1            logs each such material once (SPRITEDIAG) and, every frame, the ones drawn (SPRITEFRAME)
    bool EnvFlag(const char* name)
    {
        char b[4]{};
        return GetEnvironmentVariableA(name, b, sizeof(b)) > 0 && b[0] == '1';
    }

    bool DiagNoSprites()
    {
        static const bool on = EnvFlag("PT_DIAG_NOSPRITES");
        return on;
    }

    bool DiagSprites()
    {
        static const bool on = EnvFlag("PT_DIAG");
        return on;
    }

    // Diagnostics (PT_DIAG_MIRROR=1): the main view's draws of one frame, 200 frames after a level change or load, in
    // order with their states and material, and where the views it nests come among them (MIRRORDIAG)
    uint32_t g_mirrorDiagFrames = 0;
    uint32_t g_mirrorDiagDraws = 0;

    bool DiagMirrorFrame()
    {
        static const bool on = EnvFlag("PT_DIAG_MIRROR");
        return on && g_mirrorDiagFrames == 200;
    }

    void DiagMirrorDraw(const uint8_t* renderInterface, int primitives, int minIndex, int maxIndex, bool indexed)
    {
        if (!DiagMirrorFrame())
            return;
        auto rd = RenderDevice(renderInterface);
        auto state = [rd](State i) { return Read<uint32_t>(rd, dev::States + 4 * i); };
        pt::DrawPacket p;
        pt::Material::Capture(p, renderInterface);
        auto device = Device(rd);
        DWORD stencil = 0xFFFFFFFF, stencilFunc = 0, stencilRef = 0, zfunc = 0;
        device->GetRenderState(D3DRS_STENCILENABLE, &stencil);
        device->GetRenderState(D3DRS_STENCILFUNC, &stencilFunc);
        device->GetRenderState(D3DRS_STENCILREF, &stencilRef);
        device->GetRenderState(D3DRS_ZFUNC, &zfunc);
        pt::Float4x4 m;
        std::memcpy(&m, renderInterface + ri::LocalToWorld, sizeof(m));
        spdlog::info("MIRRORDIAG draw {} {} {}: {} prims, verts {}..{}{}, cw {:x} dw {} ab {} {}/{} at {}, stencil {} func {} ref {}, zfunc {}, "
            "kind {}, at {:.0f} {:.0f} {:.0f}",
            ++g_mirrorDiagDraws, s.opaque ? "opaque" : s.translucent ? "translucent" : "other",
            p.materialName.empty() ? "unnamed" : p.materialName, primitives, minIndex, maxIndex, indexed ? "" : " (not indexed)",
            state(ColorWrite), state(DepthWrite), state(AlphaBlend), state(SrcBlend), state(DestBlend), state(AlphaTest),
            stencil, stencilFunc, stencilRef, zfunc, static_cast<int>(pt::Material::ActiveKind(renderInterface)),
            m.m[3][0], m.m[3][1], m.m[3][2]);
    }

    // A draw of the main view's translucent list that is not glass or water
    bool SpriteDraw(const uint8_t* self)
    {
        if (!s.main || s.depth != 1 || !s.translucent || self != s.renderInterface)
            return false;
        const auto kind = pt::Material::ActiveKind(self);
        return kind != pt::Material::Kind::Glass && kind != pt::Material::Kind::Water && kind != pt::Material::Kind::Reflection;
    }

    std::unordered_map<const void*, std::string> g_spriteNames;
    std::vector<std::pair<const void*, int>> g_spriteFrame;   // material, draws this frame
    uint32_t g_spriteFrames = 0;

    void DiagSpriteDraw(const uint8_t* self, int primitives)
    {
        if (!DiagSprites())
            return;
        const void* material = pt::VolumeFog::DrawingMaterial();
        auto [it, added] = g_spriteNames.try_emplace(material);
        if (added)
        {
            it->second = pt::VolumeFog::MaterialName(material);
            if (it->second.empty())
                it->second = material ? "?" : "(no hooked material)";
            auto rd = RenderDevice(self);
            auto state = [rd](State i) { return Read<uint32_t>(rd, dev::States + 4 * i); };
            spdlog::info("SPRITEDIAG {} ({}): blend {} {}/{} zwrite {} colour {:X} alphatest {} prims {} hidden {}",
                it->second, material, state(AlphaBlend), state(SrcBlend), state(DestBlend), state(DepthWrite),
                state(ColorWrite), state(AlphaTest), primitives, pt::VolumeFog::HidingDraw());
        }
        auto f = std::find_if(g_spriteFrame.begin(), g_spriteFrame.end(), [&](const auto& e) { return e.first == material; });
        if (f == g_spriteFrame.end())
            g_spriteFrame.emplace_back(material, 1);
        else
            ++f->second;
    }

    // Diagnostics (PT_DIAG=1): the views the survey's render nests (the sky zone?), where each one's camera stands and
    // how much it draws
    int g_surveyNestedViews = 0;
    uint32_t g_surveyNestedDraws = 0;
    uint32_t g_surveySkyDraws = 0;   // the survey's draws of sky zone meshes (logged with what it keeps of them)

    void DiagSurveyNestedDraw()
    {
        if (DiagSprites())
            ++g_surveyNestedDraws;
    }

    void DiagSurveyNestedView(const uint8_t* sceneNode, int depth, uint32_t drawsBefore);

    void DiagSpriteFrame()
    {
        if (!DiagSprites())
            return;
        std::string line;
        for (const auto& [material, draws] : g_spriteFrame)
            line += fmt::format(" {}x{}", g_spriteNames[material], draws);
        spdlog::info("SPRITEFRAME f={}{}{}", g_spriteFrames++, line.empty() ? " none" : "", line);
        g_spriteFrame.clear();
    }


    // A survey draw still goes through the engine, which applies its pending state there, but writes nothing
    template <typename Draw>
    void SurveyDraw(const uint8_t* self, Draw&& draw)
    {
        auto* dev = Device(RenderDevice(self));
        static constexpr RECT emptyScissor{ 0, 0, 0, 0 };
        dev->SetScissorRect(&emptyScissor);
        dev->SetRenderState(D3DRS_SCISSORTESTENABLE, TRUE);
        draw();
        dev->SetRenderState(D3DRS_SCISSORTESTENABLE, FALSE);
    }

    // A draw of the game's we let run but write nothing (its glass, traced in its place): no colour, an empty scissor.
    // Afterwards the colour mask and scissor go back to what they were, for the engine keeps its own record of them: the
    // glass leaves alpha writes off, and forced back on the next draws (the lighthouse cave's moss) wrote their alpha
    // into the frame, which the game's bloom spread into a glow. What the engine set in the draw (it applies its pending
    // state there) stays.
    class SilencedDraw
    {
    public:
        explicit SilencedDraw(IDirect3DDevice9* device) : dev(device)
        {
            if (!dev)
                return;
            if (FAILED(dev->GetRenderState(D3DRS_COLORWRITEENABLE, &writeMask)))
                writeMask = 0x0Fu;
            if (FAILED(dev->GetRenderState(D3DRS_SCISSORTESTENABLE, &scissorOn)))
                scissorOn = FALSE;
            haveScissor = SUCCEEDED(dev->GetScissorRect(&scissor));
            dev->SetScissorRect(&Empty);
            dev->SetRenderState(D3DRS_SCISSORTESTENABLE, TRUE);
            dev->SetRenderState(D3DRS_COLORWRITEENABLE, 0);
        }

        ~SilencedDraw()
        {
            if (!dev)
                return;
            DWORD now = 0;
            if (FAILED(dev->GetRenderState(D3DRS_COLORWRITEENABLE, &now)) || now == 0)
                dev->SetRenderState(D3DRS_COLORWRITEENABLE, writeMask);
            if (FAILED(dev->GetRenderState(D3DRS_SCISSORTESTENABLE, &now)) || now == TRUE)
                dev->SetRenderState(D3DRS_SCISSORTESTENABLE, scissorOn);
            RECT rect{};
            if (haveScissor && SUCCEEDED(dev->GetScissorRect(&rect)) && std::memcmp(&rect, &Empty, sizeof(rect)) == 0)
                dev->SetScissorRect(&scissor);
        }

        SilencedDraw(const SilencedDraw&) = delete;
        SilencedDraw& operator=(const SilencedDraw&) = delete;

    private:
        static constexpr RECT Empty{ 0, 0, 0, 0 };
        IDirect3DDevice9* dev = nullptr;
        DWORD writeMask = 0x0Fu;
        DWORD scissorOn = FALSE;
        RECT scissor{};
        bool haveScissor = false;
    };

    DWORD ShaderVersion(IDirect3DVertexShader9* shader)
    {
        static std::unordered_map<IDirect3DVertexShader9*, DWORD> versions;
        if (!shader)
            return 0;
        auto [it, added] = versions.try_emplace(shader, 0);
        if (added)
        {
            UINT bytes = 0;
            std::vector<DWORD> words;
            if (SUCCEEDED(shader->GetFunction(nullptr, &bytes)) && bytes >= 4 && bytes % 4 == 0)
            {
                words.resize(bytes / 4);
                if (SUCCEEDED(shader->GetFunction(words.data(), &bytes)))
                    it->second = words[0];
            }
        }
        return it->second;
    }

    // Of the sky zone's draws, the ones that paint the sky itself (the dome, its cloud layers, the moon's glow, the haze
    // band at the horizon, the fades over it), by their materials' names: SkyBox_lgh, SkyBoxClouds01_LGH, SkyBoxMoonFade-01_CAR,
    // SkyBoxHorizon-01_CAR, SkyBoxBaseCloud_PTH, SkyboxCV4_PTH, Skybox01_BASIC_HOK, SkyBoxCloud01_HOK, Skybox01d_DPL,
    // Nuages_DPL, BlackFade_HOK, Skybox_BH, Cloud_BH, Skynight_KKS... The rest stays (mountains, the sea, buildings, painted backdrops,
    // the black below the horizon): the physical sky (Graphics.PathTracingSky) is seen behind them.
    bool SkyDome(const std::string& name)
    {
        std::string lower(name);
        std::transform(lower.begin(), lower.end(), lower.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
        for (const char* keep : { "background", "backgrd", "mountain", "ocean", "water", "wave", "build", "facade" })
            if (lower.find(keep) != std::string::npos)
                return false;
        for (const char* dome : { "sky", "cloud", "nuage", "fade", "moon" })
            if (lower.find(dome) != std::string::npos)
                return true;
        return false;
    }

    // Of the dome, a moon's glow the game painted on a card (Cargo Ship's SkyBoxMoonFade, HDR): the physical sky's moon
    // draws its own, so the game's sky that lights its clouds is taken without it (pt_sky.hlsl GameMapCS)
    bool SkyGlow(const std::string& name)
    {
        std::string lower(name);
        std::transform(lower.begin(), lower.end(), lower.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
        return lower.find("moon") != std::string::npos;
    }

    // A draw of the sky zone (the main view's nested views), for the next frame. Nothing lights the sky: its surfaces
    // are coloured by their vertex colour, which the gather keeps in place of the normal (gather.hlsl), as
    //   colour = texture * (vertex colour * tint + emissive), alpha = texture.a * vertex alpha * tint.w   (gamma units)
    // from the game's two kinds of sky shader:
    //   world shader with its lights off (retail vs_3_0, ambient o9 = v2 * c123 + c125): tint c123, emissive c125
    //   glass shader (vs_1_1 + ps_1_1: 4 * t0 * ((v2 + lights) * c29 + c28), alpha t0.a * v2.a * c29.w; the sky's lights
    //   are off): tint 4 * c29, emissive 4 * c28
    // Opaque draws end a sky ray, alpha-blended ones are laid over what is behind them (pt_shared.hlsli SkyRay).
    // Additive draws (the ocean's environment pass, glow sprites) are left out.
    void CaptureSkyDraw(const uint8_t* renderInterface, int engineType, uint32_t start, uint32_t primitives,
                        uint32_t minIndex, uint32_t numVertices)
    {
        const pt::Timing::Span span(pt::Timing::Cpu_Capture);
        auto rd = RenderDevice(renderInterface);
        auto state = [rd](State i) { return Read<uint32_t>(rd, dev::States + 4 * i); };
        if ((state(ColorWrite) & 7) != 7)
            return;
        const bool alphaBlend = state(AlphaBlend) != 0;
        const bool blended = alphaBlend && state(SrcBlend) == D3DBLEND_SRCALPHA && state(DestBlend) == D3DBLEND_INVSRCALPHA;
        if (alphaBlend && !blended && !(state(SrcBlend) == D3DBLEND_ONE && state(DestBlend) == D3DBLEND_ZERO))
            return;

        pt::DrawPacket p;
        p.primitive = static_cast<D3DPRIMITIVETYPE>(s.primitives[engineType]);
        if (p.primitive != D3DPT_TRIANGLELIST && p.primitive != D3DPT_TRIANGLESTRIP && p.primitive != D3DPT_TRIANGLEFAN)
            return;
        auto declaration = Read<IDirect3DVertexDeclaration9*>(rd, dev::Declaration);
        if (!declaration)
            return;
        const auto& attributes = Describe(declaration);
        if (attributes.position.type == D3DDECLTYPE_UNUSED || attributes.texcoord.type == D3DDECLTYPE_UNUSED || attributes.skinned)
            return;

        auto* device = Device(rd);
        auto* vs = Read<IDirect3DVertexShader9*>(rd, dev::VertexShader);
        IDirect3DPixelShader9* ps = nullptr;
        const bool world = SUCCEEDED(device->GetPixelShader(&ps)) && ps && pt::Raster::LitWorldShader(ps);
        if (ps)
            ps->Release();
        float c[2][4]{};
        if (world)
        {
            if (FAILED(device->GetVertexShaderConstantF(123, c[0], 1)) || FAILED(device->GetVertexShaderConstantF(125, c[1], 1)))
                return;
            p.tint = { c[0][0], c[0][1], c[0][2], 1.0f };
            p.emissive = { c[1][0], c[1][1], c[1][2] };
        }
        else if (ShaderVersion(vs) == D3DVS_VERSION(1, 1))
        {
            if (FAILED(device->GetVertexShaderConstantF(28, &c[0][0], 2)))
                return;
            p.tint = { 4.0f * c[1][0], 4.0f * c[1][1], 4.0f * c[1][2], c[1][3] };
            p.emissive = { 4.0f * c[0][0], 4.0f * c[0][1], 4.0f * c[0][2] };
        }
        else
            return;
        // Without a vertex colour the shaders read white for it; a world shader without one (lightmapped) has only c125
        if (attributes.color.type == D3DDECLTYPE_UNUSED && world)
            p.tint = { 0, 0, 0, 1 };

        p.position = attributes.position;
        p.normal = attributes.color;
        p.texcoord = attributes.texcoord;
        if (vs)
        {
            const auto uvRegs = UvTransformRegisters(vs);
            float rows[8]{};
            if (uvRegs.baseReg >= 0 && SUCCEEDED(device->GetVertexShaderConstantF(static_cast<UINT>(uvRegs.baseReg), rows, 2)) &&
                std::isfinite(rows[0] + rows[1] + rows[4] + rows[5]) && rows[0] * rows[0] + rows[1] * rows[1] > 1e-12f &&
                rows[4] * rows[4] + rows[5] * rows[5] > 1e-12f)
            {
                p.texcoordU = { rows[0], rows[1], rows[2], rows[3] };
                p.texcoordV = { rows[4], rows[5], rows[6], rows[7] };
            }
            else if (p.texcoord.type == D3DDECLTYPE_SHORT2)
            {
                p.texcoordU = { 1.0f / 2048.0f, 0, 0, 0 };
                p.texcoordV = { 0, 1.0f / 2048.0f, 0, 0 };
            }
        }
        p.normalUvU = p.texcoordU;
        p.normalUvV = p.texcoordV;
        if (!ReadStreams(p, rd) || !ReadIndices(p, rd, minIndex, numVertices))
            return;
        p.startIndex = start;
        p.primitiveCount = primitives;
        std::memcpy(&p.localToWorld, renderInterface + ri::LocalToWorld, sizeof(p.localToWorld));
        p.albedo = BaseTexture(rd);
        p.blend = blended ? pt::Blend::Translucent : pt::Blend::Opaque;
        p.specularStrength = 0.0f;
        p.twoSided = true;
        p.sky = true;
        // For its name and hash only: the material's own idea of the surface does not apply, the shader's constants above do
        const pt::Float4 tint = p.tint;
        const pt::Float3 emissive = p.emissive;
        pt::Material::Capture(p, renderInterface);
        p.tint = tint;
        p.emissive = emissive;
        p.emissiveMap = p.normalMap = p.specularMap = p.heightMap = nullptr;
        p.emissiveMaskScale = p.specularMaskScale = p.specularExponentScale = p.envReflectivity = p.wetness = 0.0f;
        p.specularStrength = 0.0f;
        p.mirror = false;
        p.materialType = 0;
        p.blend = blended ? pt::Blend::Translucent : pt::Blend::Opaque;
        p.albedo = BaseTexture(rd);
        p.texcoord = attributes.texcoord;
        p.normal = attributes.color;
        p.skyDome = SkyDome(p.materialName);
        p.skyGlow = p.skyDome && SkyGlow(p.materialName);
        // The zone's fog, as its world shaders apply it (pt::Raster::Fog: a plane in object space taken to the world);
        // the glass shaders' sky layers have none
        if (world)
        {
            BOOL fogOn = FALSE;
            float plane[4]{}, factor[4]{}, colour[4]{};
            pt::Float4x4 toObject;
            if (SUCCEEDED(device->GetPixelShaderConstantB(13, &fogOn, 1)) && fogOn &&
                SUCCEEDED(device->GetVertexShaderConstantF(118, plane, 1)) && SUCCEEDED(device->GetPixelShaderConstantF(1, factor, 1)) &&
                SUCCEEDED(device->GetPixelShaderConstantF(14, colour, 1)) && pt::InverseAffine(p.localToWorld, toObject))
            {
                p.skyFog = true;
                auto& sky = s.nextSkyCamera;
                if (sky.valid && !sky.fog)
                {
                    float world4[4]{};
                    for (int i = 0; i < 4; ++i)
                        world4[i] = toObject.m[i][0] * plane[0] + toObject.m[i][1] * plane[1] + toObject.m[i][2] * plane[2] + toObject.m[i][3] * plane[3];
                    // The fog at the camera that drew: the survey draws from the main view's
                    const pt::Float3 eye = s.surveySky ? pt::Capture::Current().camera.position : sky.origin;
                    sky.fogShape[0] = std::sqrt(world4[0] * world4[0] + world4[1] * world4[1] + world4[2] * world4[2]);
                    sky.fogShape[1] = eye.x * world4[0] + eye.y * world4[1] + eye.z * world4[2] + world4[3];
                    sky.fogShape[2] = factor[0];
                    sky.fogShape[3] = factor[1];
                    for (int i = 0; i < 3; ++i)
                        sky.fogColour[i] = colour[i];
                    sky.fog = std::isfinite(sky.fogShape[0] + sky.fogShape[1] + sky.fogShape[2] + sky.fogShape[3]);
                    // Diagnostics (PT_DIAG=1): the fog of the survey's sky draws beside the game's own sky view's
                    static int diagLines[2]{};
                    if (DiagSprites() && sky.fog && diagLines[s.surveySky ? 1 : 0]++ < 4)
                        spdlog::info("SKYFOGDIAG {}: u = {:.4f} + distance * {:.4g}, factor sat(sat(u) * {:.4f} + {:.4f}), colour {:.3f} {:.3f} {:.3f}",
                            s.surveySky ? "survey" : "game sky view", sky.fogShape[1], sky.fogShape[0], sky.fogShape[2],
                            sky.fogShape[3], sky.fogColour[0], sky.fogColour[1], sky.fogColour[2]);
                    static uintptr_t loggedLevel = 0;
                    if (sky.fog && std::exchange(loggedLevel, s.level) != s.level)
                        spdlog::info("PtCapture: the sky zone's fog: u = {:.3f} + distance * {:.3g}, factor sat(sat(u) * {:.3f} + {:.3f}), colour {:.3f} {:.3f} {:.3f}",
                            sky.fogShape[1], sky.fogShape[0], sky.fogShape[2], sky.fogShape[3], sky.fogColour[0], sky.fogColour[1], sky.fogColour[2]);
                }
            }
        }
        {
            static std::unordered_set<std::string> named;
            if (named.size() < 256 && named.insert(p.materialName).second)
                spdlog::info("PathTracing: sky draw {} ({}{})", p.materialName.empty() ? "unnamed" : p.materialName,
                    p.skyGlow ? "dome, glow" : p.skyDome ? "dome" : "kept", p.skyFog ? ", fogged" : "");
        }
        // Diagnostics (PT_DIAG=1): what a sky surface is drawn with, from the survey (main camera) and the game's sky view
        if (DiagSprites())
        {
            static std::unordered_set<std::string> diagNamed;
            if (diagNamed.size() < 128 && diagNamed.insert(fmt::format("{}{}", s.surveySky ? "s:" : "g:", p.materialName)).second)
                spdlog::info("SKYDRAWDIAG {} {}: tint {:.3f} {:.3f} {:.3f} {:.3f}, emissive {:.3f} {:.3f} {:.3f}, {}, {}, {}",
                    s.surveySky ? "survey" : "game", p.materialName, p.tint.x, p.tint.y, p.tint.z, p.tint.w, p.emissive.x,
                    p.emissive.y, p.emissive.z, blended ? "blended" : "opaque", world ? "world shader" : "glass shader",
                    p.skyFog ? "fogged" : "no fog");
        }
        if (p.materialHash == 0)
            p.materialHash = FallbackMaterialHash(p.albedo, false);
        IdentifyGeometry(p, rd, attributes.layoutHash);
        // Geometry rebuilt every frame would have to be gathered for a frame not begun yet
        if (p.dynamic)
            return;
        // The first pass of a surface is its base pass
        if (!s.skySeen.try_emplace(p.instanceKey, SeenDraw{ static_cast<uint32_t>(s.nextSkyDraws.size()), 0 }).second)
            return;
        pt::Capture::Carry(p);
        s.nextSkyDraws.push_back(std::move(p));
    }

    // A survey draw of a mesh that stands in a sky zone (the survey draws every zone), taken as the game's sky view takes
    // its own; which sky zone is the level's is known once the survey's render has nested its sky view (Survey)
    void SurveySkyDraw(const uint8_t* self, int type, uint32_t start, uint32_t primitives, uint32_t minIndex, uint32_t numVertices)
    {
        if (s.surveySkyZones.empty() || !s.surveyMeshZones)
            return;
        pt::Float4x4 localToWorld;
        std::memcpy(&localToWorld, self + ri::LocalToWorld, sizeof(localToWorld));
        const void* zone = s.surveyMeshZones->Find({ localToWorld.m[3][0], localToWorld.m[3][1], localToWorld.m[3][2] });
        if (!zone || std::none_of(s.surveySkyZones.begin(), s.surveySkyZones.end(), [zone](const auto& z) { return z.zone == zone; }))
            return;
        ++g_surveySkyDraws;
        const size_t before = s.nextSkyDraws.size();
        s.surveySky = true;
        CaptureSkyDraw(self, type, start, primitives, minIndex, numVertices);
        s.surveySky = false;
        if (s.nextSkyDraws.size() > before)
            s.surveySkyTaken.emplace_back(before, zone);
    }

    // Graphics.PathTracingFogSurvey: the draw under its material and blend (pt_fog_survey.cpp)
    void SurveyFogDraw(const uint8_t* self, int primitives, bool inView)
    {
        if (!pt::FogSurvey::Enabled())
            return;
        auto rd = RenderDevice(self);
        auto state = [rd](State i) { return Read<uint32_t>(rd, dev::States + 4 * i); };
        pt::FogSurvey::OnDraw(self, s.translucent, inView, static_cast<uint32_t>(primitives), state(AlphaBlend) != 0,
            state(SrcBlend), state(DestBlend));
    }



    // The game's own image of the opaque world, which the composite covers: its lit pass (every object's base pass and
    // light passes) and the shadow maps only those passes read. The engine still runs each of these draws (it applies its
    // state there, and the capture and the raster layers take the draw from it), only the D3D draw is skipped. The depth
    // prepass stays: the game's translucency, sky zone and the composite test against it. Not in the sensor modes, whose
    // composite multiplies the game's image. In the penthouse 830 draws a frame, 5% of the frame rate; the frames are the
    // same (the light passes and base passes go together: the base pass writes the glow mask to alpha, the light passes
    // replace it, and alone the base pass left the bloom over everything).
    // Debug: Graphics.PathTracingGameImage = 1 draws them, for pt_frame_orig.bmp / pt_dump_orig.bmp and
    // Graphics.PathTracingParity, which compare against that image.
    Config::Value bPtGameImage("Graphics", "PathTracingGameImage", 0);
    constexpr ptrdiff_t ShadowWidthField = 0x4CBC, ShadowHeightField = 0x4CC0;   // UD3DRenderDevice
    const uint8_t* g_filterSelf = nullptr;

    bool SkipGameDraw(IDirect3DDevice9* device)
    {
        if (!s.opaque)
        {
            // A shadow map: drawn in the main view outside its opaque and translucent lists, into a target of the shadow
            // resolution
            IDirect3DSurface9* target = nullptr;
            D3DSURFACE_DESC desc{};
            if (FAILED(device->GetRenderTarget(0, &target)) || !target)
                return false;
            target->GetDesc(&desc);
            target->Release();
            auto rd = RenderDevice(g_filterSelf);
            return desc.Width == Read<uint32_t>(rd, ShadowWidthField) && desc.Height == Read<uint32_t>(rd, ShadowHeightField);
        }
        DWORD colour = 0;
        return SUCCEEDED(device->GetRenderState(D3DRS_COLORWRITEENABLE, &colour)) && colour != 0;   // not the depth prepass
    }

    // Around one of the engine's draws in the main view: its D3D draw asks SkipGameDraw first
    class GameDrawFilter
    {
    public:
        explicit GameDrawFilter(const uint8_t* self)
        {
            if (bPtGameImage != 0 || !s.main || s.depth != 1 || s.translucent || self != s.renderInterface)
                return;
            const auto vision = pt::Capture::Current().camera.vision;
            if (vision != pt::VisionMode::Normal && vision != pt::VisionMode::Night)
                return;
            g_filterSelf = self;
            pt::Device::SetDrawFilter(&SkipGameDraw);
            on = true;
        }

        ~GameDrawFilter()
        {
            if (on)
                pt::Device::SetDrawFilter(nullptr);
        }

        GameDrawFilter(const GameDrawFilter&) = delete;
        GameDrawFilter& operator=(const GameDrawFilter&) = delete;

    private:
        bool on = false;
    };

    void __fastcall DrawPrimitive(uint8_t* self, void*, int type, int firstVertex, int primitives)
    {
        if (s.survey)
        {
            SurveyDraw(self, [&] { shDraw.thiscall<void>(self, type, firstVertex, primitives); });
            if (s.surveyNested > 0)
                DiagSurveyNestedDraw();
            if (s.surveyNested == 0 && self == s.renderInterface && type >= 0 && firstVertex >= 0 && primitives > 0)
            {
                SurveyFogDraw(self, primitives, false);
                if (s.translucent)
                    CaptureTranslucentDraw(self, type, firstVertex, primitives, 0, 0);
                else
                    CaptureDraw(self, type, firstVertex, primitives, 0, 0);
                SurveySkyDraw(self, type, firstVertex, primitives, 0, 0);
            }
            return;
        }
        {
            const bool sprite = SpriteDraw(self);
            if (sprite)
                DiagSpriteDraw(self, primitives);
            const bool suppress = ShouldSuppressTranslucentDraw(self) || pt::VolumeFog::HidingDraw() || (sprite && DiagNoSprites()) ||
                MirrorPass(self);
            SilencedDraw silenced(suppress ? Device(RenderDevice(self)) : nullptr);
            GameDrawFilter filter(self);
            shDraw.thiscall<void>(self, type, firstVertex, primitives);
        }

        if (s.main && s.depth == 1 && self == s.renderInterface && type >= 0 && firstVertex >= 0 && primitives > 0)
        {
            DiagMirrorDraw(self, primitives, firstVertex, firstVertex, false);
            SurveyFogDraw(self, primitives, true);
            RedrawRaster(self, type, { .start = static_cast<UINT>(firstVertex), .count = static_cast<UINT>(primitives) });
            if (s.translucent || LooseTranslucent(self))
                CaptureTranslucentDraw(self, type, firstVertex, primitives, 0, 0);
            else
            {
                CaptureDraw(self, type, firstVertex, primitives, 0, 0);
                CaptureCookies(self);
            }
        }
        else if (s.main && s.sky && s.depth == 2 && type >= 0 && firstVertex >= 0 && primitives > 0)
        {
            CaptureSkyDraw(self, type, firstVertex, primitives, 0, 0);
        }
    }

    void __fastcall DrawIndexedPrimitive(uint8_t* self, void*, int type, int firstIndex, int primitives, int minIndex, int maxIndex)
    {
        if (s.survey)
        {
            SurveyDraw(self, [&] { shDrawIndexed.thiscall<void>(self, type, firstIndex, primitives, minIndex, maxIndex); });
            if (s.surveyNested > 0)
                DiagSurveyNestedDraw();
            if (s.surveyNested == 0 && self == s.renderInterface && type >= 0 && firstIndex >= 0 &&
                primitives > 0 && minIndex >= 0 && maxIndex >= minIndex)
            {
                const uint32_t vertices = static_cast<uint32_t>(maxIndex) - minIndex + 1;
                SurveyFogDraw(self, primitives, false);
                if (s.translucent)
                    CaptureTranslucentDraw(self, type, firstIndex, primitives, minIndex, vertices);
                else
                    CaptureDraw(self, type, firstIndex, primitives, minIndex, vertices);
                SurveySkyDraw(self, type, firstIndex, primitives, minIndex, vertices);
            }
            return;
        }
        {
            const bool sprite = SpriteDraw(self);
            if (sprite)
                DiagSpriteDraw(self, primitives);
            const bool suppress = ShouldSuppressTranslucentDraw(self) || pt::VolumeFog::HidingDraw() || (sprite && DiagNoSprites()) ||
                MirrorPass(self);
            SilencedDraw silenced(suppress ? Device(RenderDevice(self)) : nullptr);
            GameDrawFilter filter(self);
            shDrawIndexed.thiscall<void>(self, type, firstIndex, primitives, minIndex, maxIndex);
        }

        if (s.main && s.depth == 1 && self == s.renderInterface && type >= 0 && firstIndex >= 0 && primitives > 0 && minIndex >= 0 && maxIndex >= minIndex)
        {
            DiagMirrorDraw(self, primitives, minIndex, maxIndex, true);
            SurveyFogDraw(self, primitives, true);
            RedrawRaster(self, type, { .indexed = true, .minIndex = static_cast<UINT>(minIndex),
                .numVertices = static_cast<UINT>(maxIndex - minIndex + 1), .start = static_cast<UINT>(firstIndex),
                .count = static_cast<UINT>(primitives) });
            if (s.translucent || LooseTranslucent(self))
                CaptureTranslucentDraw(self, type, firstIndex, primitives, minIndex, static_cast<uint32_t>(maxIndex) - minIndex + 1);
            else
            {
                CaptureDraw(self, type, firstIndex, primitives, minIndex, static_cast<uint32_t>(maxIndex) - minIndex + 1);
                CaptureCookies(self);
            }
        }
        else if (s.main && s.sky && s.depth == 2 && type >= 0 && firstIndex >= 0 && primitives > 0 && minIndex >= 0 && maxIndex >= minIndex)
        {
            CaptureSkyDraw(self, type, firstIndex, primitives, minIndex, static_cast<uint32_t>(maxIndex) - minIndex + 1);
        }
    }

    uint8_t* MainViewport()
    {
        auto engine = static_cast<uint8_t*>(scct::GEngine);
        auto client = engine ? Read<uint8_t*>(engine, EngineClient) : nullptr;
        auto viewports = client && Read<int>(client, ClientViewports + sizeof(void*)) > 0
            ? Read<uint8_t**>(client, ClientViewports) : nullptr;
        return viewports ? viewports[0] : nullptr;
    }

    void CheckLevel()
    {
        auto engine = static_cast<uint8_t*>(scct::GEngine);
        auto level = engine ? Read<uintptr_t>(engine, EngineLevel) : 0;
        auto levelPtr = reinterpret_cast<void*>(level);
        auto actors = levelPtr && Read<int>(levelPtr, LevelActors + sizeof(void*)) > 0
            ? Read<uintptr_t*>(levelPtr, LevelActors) : nullptr;
        auto info = actors ? actors[0] : 0;
        const bool saveLoaded = std::exchange(s.saveLoaded, false);
        if (!saveLoaded && level == s.level && info == s.levelInfo)
            return;
        s.level = level;
        s.levelInfo = info;
        s.composites = 0;
        s.levelFrames = 0;
        s.rejectBlend = s.rejectNoUv = s.rejectAdditive = s.decalDraws = s.texgenDraws = 0;
        s.surveys = 0;
        s.framesToSurvey = SurveyFirstFrames;
        s.loggedGlass.clear();
        s.loggedGlow.clear();
        s.nextSkyDraws.clear();
        s.skySeen.clear();
        s.nextSkyCamera = {};
        s.levelSkyCamera = {};
        s.levelSkyZones.clear();
        s.levelSkyZonesRead = false;
        g_mirrorDiagFrames = 0;
        s.nextTranslucentDraws.clear();
        s.tracedTranslucentKeys.clear();
        s.tracedTranslucentMats.clear();
        pt::Capture::ReleaseCarried();
        pt::Capture::LevelChanged();
        pt::FogSurvey::LevelChanged();
        // The map: the level's package (its outer), whose name picks the level's path tracing values
        std::string map;
        if (levelPtr && scct::IsReadable(levelPtr, 0x1C))
            if (auto outer = Read<uint8_t*>(levelPtr, 0x18); outer && scct::IsReadable(outer, 0x24))
                if (const char* name = scct::NameAnsi(Read<int32_t>(outer, 0x20)); name && scct::IsReadable(name, 1))
                    map = name;
        pt::LevelSettings::SetMap(map);
        spdlog::info("PtCapture: level changed, GLevel {:08X}{}", level, saveLoaded ? " (a save was loaded)" : "");
    }

    // UGameEngine::Tick, after it has run a pending LOADGAME (quickload or the menu's load) through the engine's
    // LoadGame. The load is finished before the next frame is drawn.
    void GameLoaded(SafetyHookContext&)
    {
        s.saveLoaded = true;
    }

    bool SurfaceSize(IDirect3DSurface9* surface, UINT& width, UINT& height)
    {
        D3DSURFACE_DESC desc{};
        if (!surface || FAILED(surface->GetDesc(&desc)))
            return false;
        width = desc.Width;
        height = desc.Height;
        return true;
    }

    bool GameplayView(pt::VisionMode vision)
    {
        return vision == pt::VisionMode::Normal || vision == pt::VisionMode::Thermal ||
               vision == pt::VisionMode::Night || vision == pt::VisionMode::EMF;
    }

    bool BeginMain(const uint8_t* sceneNode, const uint8_t* renderInterface)
    {
        auto viewport = Read<uint8_t*>(sceneNode, node::Viewport);
        if (!viewport || viewport != MainViewport())
            return false;
        auto actor = Read<uint8_t*>(viewport, ViewportActor);
        if (!actor)
            return false;
        const auto vision = Read<pt::VisionMode>(actor, RendMap);
        if (!GameplayView(vision))
            return false;

        auto rd = RenderDevice(renderInterface);
        IDirect3DSurface9* target = nullptr;
        if (FAILED(Device(rd)->GetRenderTarget(0, &target)) || !target)
            return false;
        UINT width = 0, height = 0, screenWidth = 0, screenHeight = 0;
        const bool sized = SurfaceSize(target, width, height) &&
                           SurfaceSize(Read<IDirect3DSurface9*>(rd, dev::BackBuffer), screenWidth, screenHeight);
        target->Release();
        if (!sized || width != screenWidth || height != screenHeight)
            return false;

        CheckLevel();
        s.mainViewport = true;
        pt::MaterialOverrides::PollInput();
        if (pt::MaterialOverrides::RendererBypassed())
        {
            s.dirty = false;
            return false;
        }
        pt::Capture::BeginFrame();
        s.declarations.clear();
        s.bufferIds.clear();
        s.skinShaders.clear();
        s.uvConstRegs.clear();
        s.colourShaders.clear();
        s.gridShaders.clear();
        s.seenDraws.clear();
        s.depthMasks.clear();
        s.seenTranslucentThisFrame.clear();
        s.dirty = false;
        s.thermalPasses = 0;

        // Prepend glass/water/reflection surfaces captured in the previous frame's DrawTranslucent
        // so indices match any dynamic draws already gathered into this frame's slot.
        if (!s.nextTranslucentDraws.empty())
        {
            for (const auto& td : s.nextTranslucentDraws)
            {
                const uint32_t idx = static_cast<uint32_t>(pt::Capture::Current().draws.size());
                pt::Capture::AddDraw(td);
                if (td.glow)   // a glow the previous frame drew after its composite (CaptureDraw)
                    continue;
                if (!td.dynamic || td.palette)
                    s.seenDraws.emplace(td.instanceKey, SeenDraw{ idx, 1000 });
                s.tracedTranslucentKeys.insert(td.instanceKey);
                if (td.materialHash != 0)
                    s.tracedTranslucentMats.insert(td.materialHash);
            }
            s.nextTranslucentDraws.clear();
        }
        // The sky zone as the previous frame drew it
        for (const auto& sd : s.nextSkyDraws)
            pt::Capture::AddDraw(sd);
        s.nextSkyDraws.clear();
        // The frame holds what they use now
        pt::Capture::ReleaseCarried();
        s.skySeen.clear();
        s.nestedViews = 0;

        pt::Camera camera;
        std::memcpy(&camera.worldToView, sceneNode + node::WorldToCamera, sizeof(camera.worldToView));
        std::memcpy(&camera.viewToClip, sceneNode + node::CameraToScreen, sizeof(camera.viewToClip));
        std::memcpy(&camera.position, sceneNode + node::ViewOrigin, sizeof(camera.position));
        camera.width = width;
        camera.height = height;
        camera.vision = vision;
        camera.valid = true;
        camera.sky = std::exchange(s.nextSkyCamera, {});
        if (pt::Capture::LevelSky() && (vision == pt::VisionMode::Normal || vision == pt::VisionMode::Night))
        {
            if (camera.sky.valid)
            {
                // Diagnostics (PT_DIAG=1): the zone's camera moving between two of its draws, which the level's sky
                // would then not follow in the frames between
                static const bool diag = [] { char b[4]{}; return GetEnvironmentVariableA("PT_DIAG", b, sizeof(b)) > 0 && b[0] == '1'; }();
                const auto& was = s.levelSkyCamera;
                if (diag && was.valid)
                {
                    float moved = std::abs(was.origin.x - camera.sky.origin.x) + std::abs(was.origin.y - camera.sky.origin.y) +
                        std::abs(was.origin.z - camera.sky.origin.z);
                    float turned = 0.0f;
                    for (int i = 0; i < 3; ++i)
                        for (int j = 0; j < 3; ++j)
                            turned = std::max(turned, std::abs(was.fromMain.m[i][j] - camera.sky.fromMain.m[i][j]));
                    if (moved > 1.0f || turned > 1e-3f)
                        spdlog::info("SKYDIAG the sky zone's camera changed: origin moved {:.1f}, direction mapping by {:.4f}", moved, turned);
                }
                s.levelSkyCamera = camera.sky;
            }
            else
                camera.sky = s.levelSkyCamera;
        }
        pt::Capture::SetCamera(camera);
        pt::Lights::Collect(camera);
        // The view is drawn into the scene colour surface, which is set as render target after this point
        const bool litView = vision == pt::VisionMode::Normal || vision == pt::VisionMode::Night;
        pt::Raster::BeginFrame(Device(rd), litView ? Read<IDirect3DSurface9*>(rd, dev::SceneColor) : nullptr);
        return true;
    }

    void Composite()
    {
        if (!s.main || !s.dirty)
            return;
        s.dirty = false;
        s.composited = true;

        auto rd = RenderDevice(s.renderInterface);
        auto device = Device(rd);
        IDirect3DSurface9* target = nullptr;
        if (FAILED(device->GetRenderTarget(0, &target)) || !target)
            return;
        const auto& frame = pt::Capture::Current();
        const bool traced = pt::Backend::RenderAndComposite(device, frame, target, true, pt::Raster::Resolve(device));
        s.tracedView = s.tracedView || traced;
        s.glassOverSkyPending = traced && s.depth > 1;   // composited as the sky zone starts: it will draw over the glass

        if (++s.composites == 300)
            pt::FogSurvey::Report();
        if (s.composites == 300)
            spdlog::info("PtCapture: level capture stats: {} decal draws traced, {} texgen (terrain) draws traced, "
                "skipped {} additive-only effect draws, {} unsupported blend draws, {} draws without UVs",
                s.decalDraws, s.texgenDraws, s.rejectAdditive, s.rejectBlend, s.rejectNoUv);

        auto& logged = traced ? s.loggedFrames : s.loggedFailures;
        if (logged.insert(frame.camera.vision).second)
        {
            size_t dynamic = 0, skinned = 0, normals = 0, specular = 0;
            for (const auto& draw : frame.draws)
            {
                dynamic += draw.dynamic;
                skinned += draw.palette != nullptr;
                normals += draw.normalMap != nullptr;
                specular += draw.specularStrength > 0 || draw.specularMaskScale > 0;
            }
            D3DSURFACE_DESC desc{};
            target->GetDesc(&desc);
            spdlog::info("PtCapture: first frame {} draws ({} dynamic, {} skinned, {} normal-mapped, {} specular, {} depth mask ranges), {} lights, target {}x{} format {} scene colour {}, traced {}, render map {}",
                frame.draws.size(), dynamic, skinned, normals, specular, s.depthMasks.size(), frame.lights.size(), desc.Width, desc.Height, static_cast<int>(desc.Format),
                Read<IDirect3DSurface9*>(rd, dev::SceneColor) == target ? "yes" : "no", traced, static_cast<uint32_t>(frame.camera.vision));
        }
        target->Release();
    }

    void DumpFinal()
    {
        auto device = Device(RenderDevice(s.renderInterface));
        IDirect3DSurface9* target = nullptr;
        if (FAILED(device->GetRenderTarget(0, &target)) || !target)
            return;
        pt::Backend::DumpFinal(device, target);
        target->Release();
    }

    // The engine gathers the actors to draw (lamps and other movable actors) from the zones its portal walk reaches from the
    // view zone, through the view frustum (10AF69F0, recursive, called from 10AFC9F0). The survey adds every zone of the
    // level once the walk is back out, so every actor is drawn.
    SafetyHookInline shZoneWalk{};
    using AddUniqueFn = int(__thiscall*)(void* array, const int* item);
    AddUniqueFn addUniqueZone = nullptr;
    int zoneWalkDepth = 0;
    int surveyZones = 0;   // the level's zone count, while the survey runs

    int __cdecl ZoneWalk(void* a1, void* a2, int zone, void* frustum, void* zones, void* a6, int a7)
    {
        ++zoneWalkDepth;
        const int result = shZoneWalk.ccall<int>(a1, a2, zone, frustum, zones, a6, a7);
        if (--zoneWalkDepth == 0 && s.survey && s.surveyNested == 0 && surveyZones > 0 && addUniqueZone)
            for (int z = 0; z < surveyZones; ++z)
                addUniqueZone(zones, &z);
        return result;
    }

    // The sky zone the game draws from a camera standing here: its SkyZoneInfo's place (nullptr if none stands near)
    const pt::Lights::SkyZone* SkyZoneAt(pt::Float3 origin, const std::vector<pt::Lights::SkyZone>& zones)
    {
        const pt::Lights::SkyZone* nearest = nullptr;
        float best = 64.0f * 64.0f;
        for (const auto& z : zones)
        {
            const float dx = z.at.x - origin.x, dy = z.at.y - origin.y, dz = z.at.z - origin.z;
            const float d = dx * dx + dy * dy + dz * dz;
            if (d < best)
            {
                best = d;
                nearest = &z;
            }
        }
        return nearest;
    }

    const pt::Lights::SkyZone* SkyZoneAt(pt::Float3 origin)
    {
        return SkyZoneAt(origin, s.surveySkyZones);
    }

    const std::vector<pt::Lights::SkyZone>& LevelSkyZones()
    {
        if (!std::exchange(s.levelSkyZonesRead, true))
            s.levelSkyZones = pt::Lights::SkyZones();
        return s.levelSkyZones;
    }

    // A view nested in the main view (or in the survey's) that is not the sky zone's: a mirror's or a warp zone's. Under
    // path tracing the game does not draw it; the rays trace what a mirror shows. Drawn, it was taken for the sky zone:
    // it composited the trace before the world was captured (the bank's washroom lost most of its walls) and its meshes
    // became sky draws.
    bool SkippedNestedView(uint8_t* sceneNode)
    {
        pt::Float3 origin{};
        std::memcpy(&origin, sceneNode + node::ViewOrigin, sizeof(origin));
        if (SkyZoneAt(origin, LevelSkyZones()))
            return false;
        // What RenderLevel would have set first: the routine that nested the view reads it next (skipped::state)
        if (Read<uint8_t*>(sceneNode, node::RenderState) == nullptr)
        {
            std::memset(skipped::state, 0, sizeof(skipped::state));
            uint32_t* zoneSeen = skipped::zoneSeen;
            std::memcpy(skipped::state + skipped::ZoneSeen, &zoneSeen, sizeof(zoneSeen));
            uint8_t* state = skipped::state;
            std::memcpy(sceneNode + node::RenderState, &state, sizeof(state));
        }
        if (!s.survey)
            s.mirrorSetup = false;   // the mirror's passes after its view stay silent (MirrorPass)
        if (DiagMirrorFrame())
            spdlog::info("MIRRORDIAG nested view from {:.0f} {:.0f} {:.0f} skipped{}, after {} draws", origin.x, origin.y, origin.z,
                s.survey ? " (survey)" : "", g_mirrorDiagDraws);
        static uintptr_t loggedLevel = 0;
        if (std::exchange(loggedLevel, s.level) != s.level)
            spdlog::info("PtCapture: a nested view from {:.0f} {:.0f} {:.0f} is no sky zone's (a mirror's): not drawn while tracing",
                origin.x, origin.y, origin.z);
        return true;
    }

    // Of the sky draws the survey took (SurveySkyDraw), those of the sky zone its sky view was drawn from; the level may
    // have more than one sky zone. Without that view, none: there is no camera to see them from.
    void KeepSurveySky(size_t skyBefore)
    {
        const auto* chosen = s.surveySkyZone > 0 && s.nextSkyCamera.valid ? SkyZoneAt(s.nextSkyCamera.origin) : nullptr;
        std::vector<pt::DrawPacket> kept;
        std::string names;
        for (const auto& [index, zone] : s.surveySkyTaken)
        {
            if (index >= s.nextSkyDraws.size())
                continue;
            auto& p = s.nextSkyDraws[index];
            if (chosen && zone == chosen->zone)
            {
                if (kept.size() < 24)
                    names += fmt::format("{}{}", names.empty() ? "" : ", ", p.materialName);
                kept.push_back(std::move(p));
            }
            else
                s.skySeen.erase(p.instanceKey);
        }
        s.nextSkyDraws.resize(std::min(skyBefore, s.nextSkyDraws.size()));
        for (auto& p : kept)
        {
            s.skySeen.insert_or_assign(p.instanceKey, SeenDraw{ static_cast<uint32_t>(s.nextSkyDraws.size()), 0 });
            s.nextSkyDraws.push_back(std::move(p));
        }
        if (chosen)
            spdlog::info("PtCapture: the survey's sky: zone {} from {:.0f} {:.0f} {:.0f} ({} sky zones in the level), {} of {} sky zone draws taken{}{}",
                s.surveySkyZone, chosen->at.x, chosen->at.y, chosen->at.z, s.surveySkyZones.size(), kept.size(),
                g_surveySkyDraws, names.empty() ? "" : ": ", names);
        else
            spdlog::info("PtCapture: the survey's sky: no sky view nested ({} sky zones in the level), {} sky zone draws left out",
                s.surveySkyZones.size(), s.surveySkyTaken.size());
        g_surveySkyDraws = 0;
        s.surveySkyTaken.clear();
    }

    // The engine draws only what the camera can see: the zones whose portals it looks through, the objects in the view
    // frustum. Geometry it skips casts no shadow and shows in no reflection or bounce. The survey draws the whole level
    // the way the engine's precache render does (viewport precaching, view zone 0: every zone, no frustum, no portals,
    // no backface skip), out of sight; its movable actors (lamps, doors) from every zone too (ZoneWalk). Its draws are traced as geometry the game did not draw this frame, which camera
    // rays pass by. Hidden actors stay out, as in the precache render.
    void Survey(uint8_t* sceneNode, uint8_t* renderInterface, int flags)
    {
        const auto vision = pt::Capture::Current().camera.vision;
        if (s.surveys > 0 || (vision != pt::VisionMode::Normal && vision != pt::VisionMode::Night) || s.framesToSurvey-- > 0)
            return;
        auto viewport = Read<uint8_t*>(sceneNode, node::Viewport);
        auto* precaching = reinterpret_cast<int*>(viewport + ViewportPrecaching);
        auto* viewZone = reinterpret_cast<int*>(sceneNode + node::ViewZone);
        const int savedPrecaching = *precaching, savedZone = *viewZone;
        // The translucent surfaces already added this frame
        const auto seen = s.seenDraws;
        const bool dirty = s.dirty;
        const size_t before = pt::Capture::Current().draws.size();
        const auto start = std::chrono::steady_clock::now();

        *precaching = 1;
        *viewZone = 0;
        {
            const auto* model = Read<const uint8_t*>(sceneNode, node::Model);
            surveyZones = model && scct::IsReadable(model + ModelNumZones, 4) ? std::clamp(Read<int>(model, ModelNumZones), 0, 64) : 0;
        }
        // The level's sky (pt::Capture::LevelSky): the game draws its sky zone only while it thinks the sky is on screen,
        // and until it first did, nothing was there for the rays that leave the level (the bank's floor, looked down at
        // after a load, reflected black for 580 frames). The survey draws the sky zones' meshes with every other zone.
        s.surveySkyZone = 0;
        s.surveySkyTaken.clear();
        s.surveySkyZones.clear();
        s.surveyMeshZones.reset();
        if (pt::Capture::LevelSky())
        {
            s.surveySkyZones = LevelSkyZones();
            s.surveyMeshZones = pt::Capture::Current().env.meshZones;
        }
        const size_t skyBefore = s.nextSkyDraws.size();
        s.survey = true;
        shRenderLevel.ccall<int>(sceneNode, renderInterface, flags);
        s.survey = false;
        surveyZones = 0;
        if (!s.surveySkyZones.empty())
            KeepSurveySky(skyBefore);
        s.surveySkyZones.clear();
        s.surveyMeshZones.reset();
        *precaching = savedPrecaching;
        *viewZone = savedZone;
        // The view's own draws are added again, as drawn. Its first nested view (the sky zone, drawn before the world)
        // composites what was captured so far: the survey alone is nothing to composite.
        s.seenDraws = seen;
        // Glass and water too, so a surface is in the scene before the game first draws it (its own capture lags a frame)
        for (auto& p : s.surveyTranslucent)
        {
            if (seen.count(p.instanceKey))
                continue;
            s.seenDraws.emplace(p.instanceKey, SeenDraw{ static_cast<uint32_t>(pt::Capture::Current().draws.size()), 1000 });
            pt::Capture::AddDraw(p);
        }
        const size_t translucent = s.surveyTranslucent.size();
        s.surveyTranslucent.clear();
        s.surveyTranslucentIndex.clear();
        s.dirty = dirty;
        pt::Capture::SetSurvey(++s.surveys);

        spdlog::info("PtCapture: survey of the level: {} draws ({} glass and water) in {:.1f} ms", pt::Capture::Current().draws.size() - before, translucent,
                std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count());
        if (DiagSprites())
        {
            spdlog::info("SURVEYDIAG the survey nested {} views, {} draws in them; main camera at {:.0f} {:.0f} {:.0f}", g_surveyNestedViews,
                g_surveyNestedDraws, pt::Capture::Current().camera.position.x, pt::Capture::Current().camera.position.y,
                pt::Capture::Current().camera.position.z);
            g_surveyNestedViews = 0;
            g_surveyNestedDraws = 0;
        }
    }

    // The sky zone's camera: where it stands, and how a direction of the main view turns into one of its own
    void RecordSkyCamera(const uint8_t* sceneNode)
    {
        pt::Float4x4 worldToSky, skyToWorld;
        std::memcpy(&worldToSky, sceneNode + node::WorldToCamera, sizeof(worldToSky));
        if (!pt::InverseAffine(worldToSky, skyToWorld))
            return;
        pt::SkyCamera sky;
        std::memcpy(&sky.origin, sceneNode + node::ViewOrigin, sizeof(sky.origin));
        const auto& main = pt::Capture::Current().camera.worldToView.m;
        for (int i = 0; i < 3; ++i)
            for (int j = 0; j < 3; ++j)
                sky.fromMain.m[i][j] = main[i][0] * skyToWorld.m[0][j] + main[i][1] * skyToWorld.m[1][j] + main[i][2] * skyToWorld.m[2][j];
        sky.fromMain.m[3][3] = 1.0f;
        sky.valid = true;
        s.nextSkyCamera = sky;
        // Once a level, for checking which zone the rays that leave the world go on into
        static uintptr_t loggedLevel = 0;
        if (std::exchange(loggedLevel, s.level) != s.level)
            spdlog::info("PtCapture: the sky zone is drawn from {:.0f} {:.0f} {:.0f}", sky.origin.x, sky.origin.y, sky.origin.z);
    }

    void DiagSurveyNestedView(const uint8_t* sceneNode, int depth, uint32_t drawsBefore)
    {
        if (!DiagSprites())
            return;
        pt::Float3 origin{};
        std::memcpy(&origin, sceneNode + node::ViewOrigin, sizeof(origin));
        float forward[3]{};
        for (int i = 0; i < 3; ++i)
            forward[i] = Read<float>(sceneNode, node::WorldToCamera + 4 * (4 * i + 2));
        const int zone = Read<int>(sceneNode, node::ViewZone);
        spdlog::info("SURVEYDIAG nested view {} at depth {}: from {:.0f} {:.0f} {:.0f}, view zone {}, forward column {:.3f} {:.3f} {:.3f}, {} draws",
            ++g_surveyNestedViews, depth, origin.x, origin.y, origin.z, zone, forward[0], forward[1], forward[2],
            g_surveyNestedDraws - drawsBefore);
    }

    int __cdecl RenderLevel(uint8_t* sceneNode, uint8_t* renderInterface, int flags)
    {
        if (s.survey)
        {
            if (SkippedNestedView(sceneNode))
                return 0;
            // The survey's render nests the sky zone's view, from the camera the game draws it with (a SkyZoneInfo stands
            // there; a mirror's view is nested too): its camera is the level's sky camera. The view itself draws nothing,
            // the survey having drawn the zone's meshes already (SurveySkyDraw).
            if (s.surveyNested == 0 && s.surveySkyZone == 0 && !s.surveySkyZones.empty())
            {
                pt::Float3 origin{};
                std::memcpy(&origin, sceneNode + node::ViewOrigin, sizeof(origin));
                const int zone = Read<int>(sceneNode, node::ViewZone);
                if (zone > 0 && zone < surveyZones && SkyZoneAt(origin))
                {
                    s.surveySkyZone = zone;
                    RecordSkyCamera(sceneNode);
                }
            }
            const uint32_t drawsBefore = g_surveyNestedDraws;
            ++s.surveyNested;
            const int result = shRenderLevel.ccall<int>(sceneNode, renderInterface, flags);
            --s.surveyNested;
            DiagSurveyNestedView(sceneNode, s.surveyNested + 1, drawsBefore);
            return result;
        }
        if (s.depth == 0 && !PathTracing_Enabled())
            return shRenderLevel.ccall<int>(sceneNode, renderInterface, flags);
        // The original returns no value (eax is what its last free left)
        if (s.main && s.depth == 1 && SkippedNestedView(sceneNode))
            return 0;

        if (++s.depth == 1)
        {
            s.composited = false;
            s.renderInterface = renderInterface;
            s.tracedView = false;
            s.mainViewport = false;
            s.main = BeginMain(sceneNode, renderInterface);
            if (s.main)
                ++g_mirrorDiagFrames;
            s.mirrorSetup = false;
            if (s.main)
                Survey(sceneNode, renderInterface, flags);
        }
        else
        {
            Composite();   // a nested view (the sky zone) starts after the opaque world
            const auto vision = pt::Capture::Current().camera.vision;
            // The sky zone, drawn from its own camera in two nested views (the first draws nothing)
            if (s.main && s.depth == 2 && (vision == pt::VisionMode::Normal || vision == pt::VisionMode::Night))
            {
                if (s.nestedViews++ == 0)
                    RecordSkyCamera(sceneNode);
                s.sky = true;
            }
        }

        const int result = shRenderLevel.ccall<int>(sceneNode, renderInterface, flags);
        if (s.depth == 2)
            s.sky = false;

        // The sky zone has drawn over the composite where traced glass stands in front of the sky: lay that glass again
        if (s.depth == 2 && std::exchange(s.glassOverSkyPending, false) && s.renderInterface)
        {
            auto device = Device(RenderDevice(s.renderInterface));
            IDirect3DSurface9* target = nullptr;
            if (SUCCEEDED(device->GetRenderTarget(0, &target)) && target)
            {
                pt::Backend::CompositeGlassOverSky(device, pt::Capture::Current(), target);
                target->Release();
            }
        }

        if (s.depth-- == 1)
        {
            Composite();
            if (s.main)
                DumpFinal();
            if (s.mainViewport && s.renderInterface)
                pt::MaterialOverrides::DrawOverlay(Device(RenderDevice(s.renderInterface)));
            if (s.main && s.renderInterface)
            {
                // The scene as it stands before the game's post-process, for the HDR output's highlights
                auto rd = RenderDevice(s.renderInterface);
                pt::Hdr::SceneDone(Device(rd), Read<IDirect3DSurface9*>(rd, dev::SceneColor),
                    s.tracedView && !g_loadingHold && pt::Capture::Current().camera.vision == pt::VisionMode::Normal);
                pt::LightLevel::Tick();
            }
            if (s.main)
            {
                pt::Capture::EndFrame();
                ++s.levelFrames;
            }
            if (s.main && s.renderInterface)
                HoldForVirtualGeometry(Device(RenderDevice(s.renderInterface)));
            s.main = false;
            s.mainViewport = false;
        }
        return result;
    }

    void __cdecl DrawOpaque(void* list, int a, int b)
    {
        if (!s.main || s.depth != 1)
            return shOpaque.ccall<void>(list, a, b);
        s.opaque = true;
        shOpaque.ccall<void>(list, a, b);
        s.opaque = false;
        // Thermal draws the opaque lists in modes 3 and 4, then maps the heat signal to its palette.
        if (pt::Capture::Current().camera.vision == pt::VisionMode::Thermal && ++s.thermalPasses == 2)
            Composite();
    }

    void __cdecl DrawEmfWorld(void* list, void* renderInterface, int flags)
    {
        if (!s.main || s.depth != 1 || pt::Capture::Current().camera.vision != pt::VisionMode::EMF)
            return shEmfWorld.ccall<void>(list, renderInterface, flags);
        s.opaque = true;
        shEmfWorld.ccall<void>(list, renderInterface, flags);
        s.opaque = false;
        Composite();
    }

    void __cdecl DrawTranslucent(void* list, int a, int b)
    {
        if (s.survey)
        {
            const bool translucent = std::exchange(s.translucent, true);
            shTranslucent.ccall<void>(list, a, b);
            s.translucent = translucent;
            return;
        }
        if (s.main && s.depth == 1)
        {
            s.mirrorSetup = false;
            Composite();
            s.translucent = true;
            shTranslucent.ccall<void>(list, a, b);
            s.translucent = false;
            DiagSpriteFrame();
            return;
        }
        shTranslucent.ccall<void>(list, a, b);
    }
}

bool pt::Capture::GameDrawsTranslucency()
{
    return (bPtNativeWaterGlass != 0) != pt::MaterialOverrides::GlassSwapped();
}

bool pt::Capture::LevelSky()
{
    return bPtLevelSky != 0;
}

void pt::Capture::OnDeviceReset()
{
    s.declarations.clear();
    s.bufferIds.clear();
    s.skinShaders.clear();
    s.uvConstRegs.clear();
    s.colourShaders.clear();
    s.gridShaders.clear();
    s.palette.reset();
    s.paletteOwner = nullptr;
    s.seenDraws.clear();
    s.depthMasks.clear();
    s.nextTranslucentDraws.clear();
    s.tracedTranslucentKeys.clear();
    s.tracedTranslucentMats.clear();
    s.seenTranslucentThisFrame.clear();
    s.nextSkyDraws.clear();
    s.skySeen.clear();
    pt::Capture::ReleaseCarried();
    s.dirty = false;
    pt::Raster::Release();
}

FEATURE(PreInit, PtCapture)
{
    if (!PathTracing_Setting() || EditorLaunchRequested())
        return;
    auto renderInterface = hook::pattern("C7 06 ? ? ? ? 33 DB 8D 8E B8 01 00 00");
    auto renderLevel = hook::pattern("81 EC E4 03 00 00 53 55 56 8B B4 24 F4 03 00 00 8B 86 1C 02 00 00");
    auto drawOpaque = hook::pattern("83 EC 30 53 55 56 8B 74 24 40 8B 1E 33 C9 57");
    auto drawTranslucent = hook::pattern("83 EC 20 8A 4C 24 2C 53 55 56 57 8B 7C 24 34");
    auto drawEmfWorld = hook::pattern("83 EC 30 53 8B 5C 24 3C 8B 03 55 56 57 68 00 00 80 3F 33 F6");
    if (renderInterface.size() != 1 || renderLevel.size() != 1 || drawOpaque.size() != 1 || drawTranslucent.size() != 1)
    {
        spdlog::error("PtCapture: patterns ri {} level {} opaque {} translucent {}, not installed", renderInterface.size(),
            renderLevel.size(), drawOpaque.size(), drawTranslucent.size());
        return;
    }

    auto vtable = *renderInterface.get_first<const uintptr_t*>(2);
    // DrawIndexedPrimitive starts mov eax, [esp+4]; push edi; mov edi, [eax*4 + primitive table]
    auto drawIndexed = reinterpret_cast<const uint8_t*>(vtable[17]);
    if (std::memcmp(drawIndexed + 5, "\x8B\x3C\x85", 3) != 0)
    {
        spdlog::error("PtCapture: DrawIndexedPrimitive not recognised, not installed");
        return;
    }
    s.primitives = Read<const uint32_t*>(drawIndexed, 8);

    shDraw = safetyhook::create_inline(reinterpret_cast<void*>(vtable[16]), DrawPrimitive);
    shDrawIndexed = safetyhook::create_inline(reinterpret_cast<void*>(vtable[17]), DrawIndexedPrimitive);
    shRenderLevel = safetyhook::create_inline(renderLevel.get_first(), RenderLevel);
    if (auto zoneWalk = hook::pattern("81 EC 28 02 00 00 8B 8C 24 3C 02 00 00 53 55 56 57 8D 84 24 44 02 00 00 50 E8"); zoneWalk.size() == 1)
    {
        auto* at = zoneWalk.get_first<uint8_t>();
        addUniqueZone = reinterpret_cast<AddUniqueFn>(at + 30 + Read<int32_t>(at, 26));
        shZoneWalk = safetyhook::create_inline(at, ZoneWalk);
    }
    if (!shZoneWalk)
        spdlog::warn("PtCapture: the zone walk is not hooked: the level's survey leaves out the actors of zones the camera does not see");
    shOpaque = safetyhook::create_inline(drawOpaque.get_first(), DrawOpaque);
    shTranslucent = safetyhook::create_inline(drawTranslucent.get_first(), DrawTranslucent);
    if (!shDraw || !shDrawIndexed || !shRenderLevel || !shOpaque || !shTranslucent)
    {
        spdlog::error("PtCapture: hooks draw {} indexed {} level {} opaque {} translucent {}", !!shDraw, !!shDrawIndexed,
            !!shRenderLevel, !!shOpaque, !!shTranslucent);
        shDraw = {};
        shDrawIndexed = {};
        shRenderLevel = {};
        shOpaque = {};
        shTranslucent = {};
        return;
    }
    auto setSkinPalette = hook::pattern("8B 89 A4 01 00 00 8B 81 3C 4D 00 00 8B 4C 24 08 8B 10 8D 0C 49 51 8B 4C 24 08 51 6A 24 50 FF 92 78 01 00 00");
    if (setSkinPalette.size() == 1)
        shSkinPalette = safetyhook::create_inline(setSkinPalette.get_first(), SetSkinPalette);
    if (!shSkinPalette)
        spdlog::warn("PtCapture: bone palette unavailable, skinned characters use game rendering");
    if (drawEmfWorld.size() == 1)
        shEmfWorld = safetyhook::create_inline(drawEmfWorld.get_first(), DrawEmfWorld);
    if (!shEmfWorld)
        spdlog::warn("PtCapture: EMF world pass unavailable, EMF uses game rendering");
    // mov edx, [esi]; push eax; mov ecx, esi; call [edx+0xEC] (LoadGame); mov ecx, [esi+0x44]; ...
    auto gameLoaded = hook::pattern("8B 16 50 8B CE FF 92 EC 00 00 00 8B 4E 44 8B 51 2C 8B 0A 8B 49 30 8B 99 98 03 00 00");
    if (gameLoaded.size() == 1)
        shGameLoaded = safetyhook::create_mid(gameLoaded.get_first(11), GameLoaded);
    if (!shGameLoaded)
        spdlog::warn("PtCapture: save loads not hooked, a quickload in the map already loaded keeps the tracer's level state");
    pt::Material::Install(vtable);
    pt::FogSurvey::Install(vtable);
    // The survey lists the fake fog, so it sees it drawn
    if (!pt::FogSurvey::Enabled())
        pt::VolumeFog::InstallHide(vtable);
    spdlog::info("PtCapture: installed");
}

bool PathTracing_LevelPreparing(float& progress, std::string& status)
{
    if (!PathTracing_Enabled() || !pt::Backend::Ready())
        return false;
    // A few traced frames first (the level's first draws, its lights), then the survey of the whole level
    if (s.levelFrames < 3 || s.surveys == 0)
    {
        progress = 0.0f;
        status = "Surveying the level";
        return true;
    }
    return pt::Backend::Preparing(progress, status);
}

void PathTracing_SetLoadingHold(bool on)
{
    g_loadingHold = on;
}

void PathTracing_DrawText(IDirect3DDevice9* device, float x, float y, float scale, uint32_t argb, const std::string& text)
{
    pt::MaterialOverrides::DrawTextLine(device, x, y, scale, argb, text);
}
