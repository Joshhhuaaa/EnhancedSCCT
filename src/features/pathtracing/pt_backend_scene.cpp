#include "stdafx.h"
#include "pt_backend_internal.hpp"
#include "pt_timing.hpp"
#include "pt_level_settings.hpp"
#include "pt_water.hpp"
#include "pt_vg.hpp"

#include <atomic>
#include <chrono>
#include <list>
#include <condition_variable>
#include <deque>
#include <array>
#include <bit>
#include <map>
#include <set>
#include <mutex>
#include <thread>
#include <unordered_set>

// Scene side of the backend: geometry gather into the unified vertex/index arenas, BLAS cache, persistent static
// instances, the per-frame TLAS, texture copies and light records.
//
// Arena layout (vertex and index alike): [static region | dynamic region per frame slot]. Static geometry is
// gathered once per (geometryKey, revision) and lives until the level changes; dynamic draws are gathered when they
// are issued, into the slot of the frame that will trace them.

namespace
{
    using namespace pt;
    using namespace pt::bk;

    constexpr uint32_t VertexStride     = 32;
    constexpr uint32_t StaticVertices   = 1536 * 1024;   // 48 MB
    constexpr uint32_t DynamicVertices  = 512 * 1024;    // per slot: about 4x the busiest level's frames (92K on 06_Hokkaido)
    constexpr uint32_t StaticIndices    = 6 * 1024 * 1024;
    constexpr uint32_t DynamicIndices   = 2 * 1024 * 1024;   // per slot: about 4x the busiest level's frames (542K on 06_Hokkaido)
    constexpr uint32_t MaxDrawVertices  = 1 << 20;
    constexpr uint32_t MaxDrawTriangles = 1 << 20;
    constexpr uint64_t BlasChunkSize    = 32ull << 20;
    constexpr size_t   MaxBlasChunks    = 16;
    constexpr uint64_t DynamicBlasSize  = 32ull << 20;   // per slot to begin with; ReserveDynamicBlas grows it to the frame's need
    constexpr uint64_t ScratchSize      = 32ull << 20;   // BLAS build scratch to begin with; GrowScratch makes it more
    constexpr uint32_t MaxStatics       = MaxInstances - MaxDynamic;
    constexpr uint32_t MaxTextureCopies = 512;           // per frame, the rest wait a frame

    struct GeoKey
    {
        uint64_t key;
        uint32_t revision;
        bool operator==(const GeoKey&) const = default;
    };

    struct GeoKeyHash
    {
        size_t operator()(const GeoKey& k) const
        {
            return std::hash<uint64_t>()(k.key ^ (static_cast<uint64_t>(k.revision) * 0x9E3779B97F4A7C15ull));
        }
    };

    struct Geometry
    {
        uint32_t vertexBase = 0, vertexCount = 0, indexBase = 0, indexCount = 0;
        D3D12_GPU_VIRTUAL_ADDRESS blas = 0;   // 0: the gather failed, never traced
        // A loose replacement mesh's part (pt_loose_assets.cpp, GatherLooseMesh): its material set (0: none) and its own
        // uvs, which the original's uv transforms and maps do not fit
        uint32_t looseMaterial = 0;
        bool     looseMesh = false;
    };

    struct Instance
    {
        uint64_t               instanceKey = 0;
        uint64_t               lastSeenFrame = 0;   // the game drew it; 0 when only surveyed
        uint64_t               surveyFrame = 0;     // the last survey of the level had it
        uint64_t               materialHash = 0;
        std::string            materialName;
        Float3                 worldAnchor{};
        bool                   inWorldSpace = false;
        Geometry               geometry;
        Float4x4               localToWorld{};
        Float4x4               prevLocalToWorld{};
        IDirect3DBaseTexture9* albedo = nullptr;
        IDirect3DBaseTexture9* normalMap = nullptr;
        IDirect3DBaseTexture9* specularMap = nullptr;
        IDirect3DBaseTexture9* emissiveMap = nullptr;
        IDirect3DBaseTexture9* heightMap = nullptr;
        float                  heightScale = 0.0f;
        Float4                 parallax{};       // the game's parallax constants (DrawPacket::parallax)
        Float4                 tint{};
        Float4                 uvRowU{ 1, 0, 0, 0 };
        Float4                 uvRowV{ 0, 1, 0, 0 };
        Float4                 normalUvRowU{ 1, 0, 0, 0 };
        Float4                 normalUvRowV{ 0, 1, 0, 0 };
        bool                   normalUvFromPosition = false;   // DrawPacket::normalUvFromPosition
        uint8_t                environmentPasses = 0;          // DrawPacket::environmentPasses
        Float3                 emissive{};
        float                  emissiveMaskScale = 0;
        bool                   unlit = false;    // drawn with the game's unlit shader: texture * unlitColour is its light
        Float3                 unlitColour{};
        // A light of the emissive lighting (DrawPacket::glow): glowTexture * glowColour; glowOnly, no ray meets it
        bool                   glow = false;
        bool                   glowOnly = false;
        bool                   glowParticle = false;
        bool                   glowSideFade = false;
        Float3                 glowColour{};
        IDirect3DBaseTexture9* glowTexture = nullptr;
        // The actor that places it (DrawPacket::actor), its pose and this mesh's transform when the game last drew it:
        // while the game does not draw it, it moves with the actor (FollowActors)
        const void*            actor = nullptr;
        Float4x4               actorPose{};
        Float4x4               placedLocalToWorld{};
        float                  specularStrength = 0, specularExponent = 1;
        Float3                 specularColor{ 1, 1, 1 };
        Float4                 envFresnel{ 0, 1, 0, 0 };
        float                  specularMaskScale = 0, specularExponentScale = 0;
        float                  envReflectivity = 0;
        float                  wetness = 0;
        bool                   deepWater = false;
        uint32_t               specularChannel = 2;
        uint32_t               materialType = 0;
        uint32_t               receiverMask = WorldReceiver;
        bool                   masked = false;
        bool                   translucent = false;
        bool                   decal = false;
        bool                   mirror = false;
        bool                   twoSided = false; // drawn without culling, not skinned: light comes through it
        bool                   sky = false;      // the sky zone: only rays that leave the world see it
        bool                   skyDome = false;  // its dome: the physical sky replaces it (pt_capture.cpp SkyDome)
        bool                   skyGlow = false;  // of its dome, a painted moon glow (pt_capture.cpp SkyGlow)
        bool                   skyFog = false;   // the game fogs it (SkyCamera::fog)
        bool                   facade = false;   // a building's outside wall, rooms behind its window panes (IsFacade)
        bool                   vertexColour = false;   // glass gathered with its vertex colour (RecordGather)
        float                  alphaRef = 0.5f;
        uint64_t               layerGroup = 0;   // glass layered over the same surface (LinkGlassLayers)
        uint32_t               layerOrder = 0;
        GlassLighting          glassLighting = GlassLighting::Unknown;
        Float3                 glassAmbient{};
        GlassVertexLights      glassLights{};
    };

    struct DynamicEntry
    {
        uint32_t drawIndex;
        Geometry geometry;
        D3D12_RAYTRACING_ACCELERATION_STRUCTURE_PREBUILD_INFO prebuild{};   // ReserveDynamicBlas
    };

    struct Counts
    {
        uint32_t vertices = 0, triangles = 0, firstVertex = 0;
    };

    struct PendingBuild
    {
        D3D12_RAYTRACING_GEOMETRY_DESC geometry;
        bool                           dynamic;
        D3D12_GPU_VIRTUAL_ADDRESS      dest;
        uint64_t                       scratchSize;
    };

    // Root constants of gather.hlsl
    struct GatherConstants
    {
        uint32_t posOffset, posStride, posType, posLimit;
        uint32_t nrmOffset, nrmStride, nrmType, nrmLimit;
        uint32_t uvOffset, uvStride, uvType, uvLimit;
        uint32_t indexMode, indexLimit, primitive, primCount;
        uint32_t startIndex, firstVertex, minIndex, numVertices;
        uint32_t outVertexBase, outIndexBase, skinRowCount, surfaceOffsetBits;
        uint32_t boneIndexOffset, boneIndexStride, boneIndexType, boneIndexLimit;
        uint32_t weightOffset, weightStride, weightType, weightLimit;
    };
    static_assert(sizeof(GatherConstants) == 32 * 4);

    struct Source
    {
        D3D12_GPU_VIRTUAL_ADDRESS va = 0;
        uint32_t offset = 0, stride = 0, type = D3DDECLTYPE_UNUSED, limit = 0;
    };

    struct Logged
    {
        bool arena, blas, dynamics, lights, scratch, unwrappedBuffer, copiedBuffer, lostBuffer, cookies;
        size_t unmatchedReceiverLights;
    } logged{};

    Buffer vertexArena, indexArena;
    uint32_t staticVertexUsed = 0, staticIndexUsed = 0;
    uint32_t dynamicVertexUsed = 0, dynamicIndexUsed = 0;
    uint64_t dynamicFrame = UINT64_MAX;
    constexpr uint32_t PalettePageRows = 4096; // one 64 KiB upload page
    std::vector<Buffer> palettePages[FramesInFlight];
    uint32_t paletteCursor = 0;
    std::vector<DynamicEntry> dynamics;

    std::vector<Buffer> blasChunks;
    uint64_t blasChunkUsed = 0;
    Buffer dynamicBlas[FramesInFlight];
    uint64_t dynamicBlasUsed = 0;
    Buffer scratch;
    Buffer tlas, tlasScratch;
    // Virtual geometry's flat markers apart (VirtualGeometryOwnMarkers): their acceleration structure, its instances
    bool markersApart = false;
    uint32_t markerCount = 0;
    Buffer markerTlas, markerTlasScratch, markerDescs[FramesInFlight];
    Buffer instanceDescs[FramesInFlight], records[FramesInFlight], lightBuffers[FramesInFlight];
    constexpr uint32_t GridSide = 12;
    constexpr uint32_t GridCells = GridSide * GridSide * GridSide;
    constexpr uint32_t MaxGridLightEntries = 393216;
    constexpr uint32_t MaxGridWords = GridCells * 2 + MaxGridLightEntries;
    // After the grid, in the same buffer (pt_shared.hlsli RECEIVER_*): per receiver id its first entry's word and
    // entry count, then the entries: light index, diffuse colour and bias, specular colour and bias, falloff plane
    constexpr uint32_t ReceiverBase = MaxGridWords;
    constexpr uint32_t ReceiverEntryWords = 13;
    constexpr uint32_t MaxReceiverEntries = 16384;
    constexpr uint32_t ReceiverWords = 2 * Raster::MaxReceivers + ReceiverEntryWords * MaxReceiverEntries;
    constexpr uint32_t UnknownReceiver = 0xFFFFFFFF;   // entry count of a receiver left to the grid
    // The game binds a light of this colour or less where an object has no light in a slot
    constexpr float UnlitColour = 0.01f;
    static_assert(ReceiverBase == 396672, "RECEIVER_BASE in pt_shared.hlsli");
    Buffer lightGrids[FramesInFlight];
    std::array<std::vector<uint32_t>, GridCells> cellLights;

    std::unordered_map<GeoKey, Geometry, GeoKeyHash> geometries;
    std::list<Instance> worldInstances;
    std::unordered_map<uint64_t, std::list<Instance>::iterator> worldByKey;
    std::unordered_set<uint64_t> skyKeys;   // the sky zone's draws: kept out of the world when the survey draws them too
    // The level's sky zone (Capture::LevelSky): each static mesh of it as the game last drew it, traced in every frame
    // whether or not the game draws the zone in this one (until the scene is cleared: a new level, a device reset)
    std::unordered_map<uint64_t, Instance> levelSky;
    uint32_t lastSurvey = 0;           // Frame::survey of the latest survey seen
    uint64_t lastSurveyFrame = 0;      // and its frame
    std::vector<PendingBuild> pending;
    std::vector<Instance> frameInstances;
    std::vector<const Instance*> submittedInstances;
    // The emissive lighting's table of glowing meshes (PlanEmitters), and per submitted instance its first triangle in it
    Buffer emitTables[FramesInFlight];
    std::vector<uint32_t> emitFirstTriangle;
    uint32_t buildsSinceClear = 0;
    std::string roomNames;             // the rooms' materials last logged

    struct PrevPose
    {
        D3D12_GPU_VIRTUAL_ADDRESS blas = 0;
        uint64_t                  materialHash = 0;
        uint32_t                  vertexCount = 0;
        Float3                    anchor{};
        Float4x4                  localToWorld{};
        bool                      dynamic = false;
        bool                      matched = false;
    };
    std::vector<PrevPose> prevFramePoses;
    std::vector<PrevPose> curFramePoses;

    Float4x4 FindPrevTransform(const Instance& inst, bool isDynamic)
    {
        if (inst.inWorldSpace)
            return inst.localToWorld;
        constexpr float maxDistSq = 220.0f * 220.0f;
        float bestDistSq = maxDistSq;
        PrevPose* best = nullptr;
        for (auto& p : prevFramePoses)
        {
            if (p.matched || p.dynamic != isDynamic)
                continue;
            if (!isDynamic && p.blas != inst.geometry.blas)
                continue;
            if (isDynamic && (p.materialHash != inst.materialHash || p.vertexCount != inst.geometry.vertexCount))
                continue;
            const float dx = p.anchor.x - inst.worldAnchor.x;
            const float dy = p.anchor.y - inst.worldAnchor.y;
            const float dz = p.anchor.z - inst.worldAnchor.z;
            const float d2 = dx * dx + dy * dy + dz * dz;
            if (d2 < bestDistSq)
            {
                bestDistSq = d2;
                best = &p;
            }
        }
        if (best)
        {
            best->matched = true;
            return best->localToWorld;
        }
        return inst.localToWorld;
    }

    uint64_t Align(uint64_t value, uint64_t alignment)
    {
        return (value + alignment - 1) & ~(alignment - 1);
    }

    bool Traced(const DrawPacket& draw)
    {
        return draw.blend == Blend::Opaque || draw.blend == Blend::Masked || draw.blend == Blend::Translucent ||
               draw.blend == Blend::Decal;
    }

    bool CountDraw(const DrawPacket& draw, Counts& c)
    {
        const auto& position = draw.position;
        if (draw.primitiveCount == 0 || draw.primitiveCount > MaxDrawTriangles || position.type == D3DDECLTYPE_UNUSED ||
            position.stream >= MaxStreams || !draw.streams[position.stream].buffer || draw.streams[position.stream].stride == 0)
            return false;

        c.triangles = draw.primitiveCount;
        switch (draw.primitive)
        {
        case D3DPT_TRIANGLELIST:  c.vertices = draw.primitiveCount * 3; break;
        case D3DPT_TRIANGLESTRIP:
        case D3DPT_TRIANGLEFAN:   c.vertices = draw.primitiveCount + 2; break;
        default:                  return false;
        }

        if (draw.indexBuffer)
        {
            c.vertices = draw.numVertices;
            c.firstVertex = static_cast<uint32_t>(draw.baseVertex + static_cast<int32_t>(draw.minIndex));
        }
        else
        {
            c.firstVertex = draw.startIndex;
        }
        return c.vertices > 0 && c.vertices <= MaxDrawVertices;
    }

    struct BufferData
    {
        IDirect3DResource9*       resource = nullptr;
        D3D12_GPU_VIRTUAL_ADDRESS va = 0;
        uint32_t                  size = 0;    // from va
        uint32_t                  base = 0;    // the byte of the game's buffer at va
        bool                      rewritten = false;   // a dynamic buffer: its copy serves only the draw it was made for
    };
    // Bytes of a game buffer one draw reads; length 0: all of it
    struct BufferRange
    {
        uint32_t begin = 0, length = 0;
    };
    std::vector<BufferData> uploads;   // the frame slot's copies of the game's buffers

    void LogFirstBuffer(IDirect3DResource9* resource, bool unwrapped, uint64_t size)
    {
        bool& done = unwrapped ? logged.unwrappedBuffer : logged.copiedBuffer;
        if (done || resource->GetType() != D3DRTYPE_VERTEXBUFFER)
            return;
        done = true;
        const char* path = unwrapped ? "unwrapped" : "copied through D3D9 Lock";
        D3DVERTEXBUFFER_DESC desc{};
        static_cast<IDirect3DVertexBuffer9*>(resource)->GetDesc(&desc);
        spdlog::info("PathTracing: first vertex buffer {}, D3D9 size {} usage {:#x} pool {}, D3D12 size {}",
            path, desc.Size, desc.Usage, static_cast<int>(desc.Pool), size);
    }

    // Copies of the game's buffers for the frame slot's submissions: pages of one upload ring per slot, rewound when
    // the slot comes round again (a committed resource per copy cost more than the rest of the frame)
    constexpr uint64_t UploadPageBytes = 4ull << 20;
    std::vector<Buffer> uploadPages[FramesInFlight];
    size_t uploadPage = 0;
    uint64_t uploadUsed = 0;

    uint8_t* UploadSpace(uint64_t size, D3D12_GPU_VIRTUAL_ADDRESS& va)
    {
        size = (size + 255) & ~255ull;
        auto& pages = uploadPages[Slot()];
        while (uploadPage < pages.size() && uploadUsed + size > pages[uploadPage].size)
        {
            ++uploadPage;
            uploadUsed = 0;
        }
        if (uploadPage == pages.size())
        {
            Buffer page;
            if (!CreateBuffer(page, std::max(size, UploadPageBytes), D3D12_HEAP_TYPE_UPLOAD, D3D12_RESOURCE_FLAG_NONE,
                    "D3D9 geometry uploads"))
                return nullptr;
            pages.push_back(page);
        }
        const Buffer& page = pages[uploadPage];
        va = page.Va() + uploadUsed;
        uint8_t* space = page.mapped + uploadUsed;
        uploadUsed += size;
        return space;
    }

    // D3D9On12 can refuse to unwrap both managed and default-pool geometry. Lock snapshots before the next discard: a
    // dynamic buffer only the part `range` covers, which is all one draw reads of it, a managed one whole for every draw
    bool UploadLocked(IDirect3DResource9* resource, const BufferRange& range, BufferData& out)
    {
        const Timing::Span span(Timing::Cpu_Copy);
        UINT size = 0;
        DWORD usage = 0;
        D3DPOOL pool = D3DPOOL_DEFAULT;
        const bool vertices = resource->GetType() == D3DRTYPE_VERTEXBUFFER;
        if (vertices)
        {
            D3DVERTEXBUFFER_DESC desc{};
            if (FAILED(static_cast<IDirect3DVertexBuffer9*>(resource)->GetDesc(&desc)))
                return false;
            size = desc.Size; usage = desc.Usage; pool = desc.Pool;
        }
        else if (resource->GetType() == D3DRTYPE_INDEXBUFFER)
        {
            D3DINDEXBUFFER_DESC desc{};
            if (FAILED(static_cast<IDirect3DIndexBuffer9*>(resource)->GetDesc(&desc)))
                return false;
            size = desc.Size; usage = desc.Usage; pool = desc.Pool;
        }
        if (size == 0 || (pool == D3DPOOL_DEFAULT && (usage & D3DUSAGE_WRITEONLY)))
            return false;

        const bool rewritten = (usage & D3DUSAGE_DYNAMIC) != 0;
        uint32_t begin = 0, length = size;
        if (rewritten && range.length > 0)
        {
            begin = std::min(range.begin & ~3u, size);
            length = std::min(range.begin + range.length - begin, size - begin);
        }
        if (length == 0)
            return false;

        // The game has written what the draw reads: no need to wait for the GPU to finish with the buffer
        const DWORD flags = D3DLOCK_READONLY | (rewritten ? D3DLOCK_NOOVERWRITE : 0);
        void* data = nullptr;
        const HRESULT hr = vertices ? static_cast<IDirect3DVertexBuffer9*>(resource)->Lock(begin, length, &data, flags)
                                    : static_cast<IDirect3DIndexBuffer9*>(resource)->Lock(begin, length, &data, flags);
        if (FAILED(hr) || !data)
            return false;
        D3D12_GPU_VIRTUAL_ADDRESS va = 0;
        uint8_t* copy = UploadSpace(length, va);
        if (copy)
            memcpy(copy, data, length);
        if (vertices)
            static_cast<IDirect3DVertexBuffer9*>(resource)->Unlock();
        else
            static_cast<IDirect3DIndexBuffer9*>(resource)->Unlock();
        if (!copy)
            return false;

        out = { resource, va, length, begin, rewritten };
        return true;
    }

    bool GetBuffer(List* list, Unwrapper& unwrapper, IDirect3DResource9* resource, const BufferRange& range, BufferData& out)
    {
        for (const auto& u : uploads)
        {
            const bool covers = !u.rewritten || (range.length > 0 ? range.begin >= u.base && range.begin + range.length <= u.base + u.size
                                                                  : u.base == 0);
            if (u.resource == resource && covers)
            {
                out = u;
                return true;
            }
        }

        ID3D12Resource* r = nullptr;
        {
            const Timing::Span span(Timing::Cpu_Unwrap);
            r = unwrapper.Get(list, resource, D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
        }
        if (r)
        {
            out = { resource, r->GetGPUVirtualAddress(), static_cast<uint32_t>(std::min<uint64_t>(r->GetDesc().Width, UINT32_MAX)) };
            LogFirstBuffer(resource, true, out.size);
            return true;
        }
        if (!UploadLocked(resource, range, out))
        {
            if (!logged.lostBuffer)
                spdlog::warn("PathTracing: a buffer of type {} can be neither unwrapped nor read, its draws are not traced",
                    static_cast<int>(resource->GetType()));
            logged.lostBuffer = true;
            return false;
        }
        LogFirstBuffer(resource, false, out.size);
        uploads.push_back(out);
        return true;
    }

    bool Attribute(List* list, Unwrapper& unwrapper, const DrawPacket& draw, const Counts& counts, const pt::Attribute& attribute,
        Source& out)
    {
        out = {};
        if (attribute.type == D3DDECLTYPE_UNUSED || attribute.stream >= MaxStreams)
            return false;
        const Stream& stream = draw.streams[attribute.stream];
        BufferData data;
        const BufferRange range{ stream.offset + counts.firstVertex * stream.stride, counts.vertices * stream.stride };
        if (!stream.buffer || stream.stride == 0 || !GetBuffer(list, unwrapper, stream.buffer, range, data))
            return false;

        out.va = data.va;
        // A partial copy starts at data.base: the gather's offset + vertex * stride wraps round to the copy's byte
        out.offset = stream.offset + attribute.offset - data.base;
        out.stride = stream.stride;
        out.type = attribute.type;
        out.limit = data.size;
        return true;
    }

    D3D12_GPU_VIRTUAL_ADDRESS UploadPalette(const SkinPalette& palette)
    {
        const auto count = static_cast<uint32_t>(palette.size());
        if (!count || count > MaxPaletteRows)
            return 0;
        uint32_t offset = paletteCursor % PalettePageRows;
        if (offset + count > PalettePageRows)
        {
            paletteCursor += PalettePageRows - offset;
            offset = 0;
        }
        if (paletteCursor >= MaxDynamic * (MaxPaletteRows + 1u) + PalettePageRows)
            return 0;
        auto& pages = palettePages[Slot()];
        if (paletteCursor / PalettePageRows == pages.size())
        {
            Buffer page;
            if (!CreateBuffer(page, PalettePageRows * sizeof(Float4), D3D12_HEAP_TYPE_UPLOAD, D3D12_RESOURCE_FLAG_NONE, "bone palettes"))
                return 0;
            pages.push_back(page);
        }
        auto& page = pages[paletteCursor / PalettePageRows];
        const size_t bytes = offset * sizeof(Float4);
        memcpy(page.mapped + bytes, palette.data(), count * sizeof(Float4));
        paletteCursor += count;
        return page.Va() + bytes;
    }

    bool RecordGather(List* list, Unwrapper& unwrapper, const DrawPacket& draw, const Counts& counts, const Geometry& g)
    {
        Source pos, nrm, uv;
        if (!Attribute(list, unwrapper, draw, counts, draw.position, pos))
            return false;
        if (!Attribute(list, unwrapper, draw, counts, draw.normal, nrm))
            nrm = { pos.va, 0, 0, D3DDECLTYPE_UNUSED, 0 };
        if (!Attribute(list, unwrapper, draw, counts, draw.texcoord, uv))
            uv = { pos.va, 0, 0, D3DDECLTYPE_UNUSED, 0 };

        GatherConstants c{};
        Source bones = pos, weights = pos;
        D3D12_GPU_VIRTUAL_ADDRESS palette = pos.va;
        if (draw.palette)
        {
            if (!Attribute(list, unwrapper, draw, counts, draw.blendIndices, bones) || !Attribute(list, unwrapper, draw, counts, draw.blendWeights, weights))
                return false;
            palette = UploadPalette(*draw.palette);
            if (!palette)
                return false;
            c.skinRowCount = static_cast<uint32_t>(draw.palette->size());
            c.boneIndexOffset = bones.offset; c.boneIndexStride = bones.stride; c.boneIndexType = bones.type; c.boneIndexLimit = bones.limit;
            c.weightOffset = weights.offset; c.weightStride = weights.stride; c.weightType = weights.type; c.weightLimit = weights.limit;
        }
        // The ocean grid's rows go where a palette would (gather.hlsl POS_GRID)
        else if (draw.grid)
        {
            const SkinPalette rows(std::begin(draw.gridRows), std::end(draw.gridRows));
            palette = UploadPalette(rows);
            if (!palette)
                return false;
        }
        D3D12_GPU_VIRTUAL_ADDRESS indexVa = pos.va;
        uint32_t startIndex = draw.startIndex;
        if (draw.indexBuffer)
        {
            c.indexMode = draw.indexFormat == D3DFMT_INDEX32 ? 4 : 2;
            const uint32_t indices = draw.primitive == D3DPT_TRIANGLELIST ? counts.triangles * 3 : counts.triangles + 2;
            BufferData ib;
            if (!GetBuffer(list, unwrapper, draw.indexBuffer, { draw.startIndex * c.indexMode, indices * c.indexMode }, ib))
                return false;
            indexVa = ib.va;
            c.indexLimit = ib.size;
            startIndex -= ib.base / c.indexMode;   // a partial copy starts at ib.base
        }

        c.posOffset = pos.offset; c.posStride = pos.stride; c.posType = pos.type | (draw.grid ? 0x100u : 0u); c.posLimit = pos.limit;
        c.nrmOffset = nrm.offset; c.nrmStride = nrm.stride; c.nrmType = nrm.type; c.nrmLimit = nrm.limit;
        // The sky zone's draws carry their vertex colour in the normal slot (pt_capture.cpp CaptureSkyDraw)
        if (draw.sky)
            c.nrmType |= 0x100u;
        // Glass that the game colours per vertex: the colour comes in the bone index slot, which unskinned draws leave free,
        // and is stored with the normal packed (gather.hlsl NRM_WITH_COLOUR)
        else if (draw.color.type != D3DDECLTYPE_UNUSED && !draw.palette)
        {
            Source colour;
            if (Attribute(list, unwrapper, draw, counts, draw.color, colour))
            {
                bones = colour;
                c.boneIndexOffset = colour.offset; c.boneIndexStride = colour.stride; c.boneIndexType = colour.type; c.boneIndexLimit = colour.limit;
            }
            else
                c.boneIndexType = D3DDECLTYPE_UNUSED;
            c.nrmType |= 0x200u;
        }
        c.uvOffset  = uv.offset;  c.uvStride  = uv.stride;  c.uvType  = uv.type;  c.uvLimit  = uv.limit;
        c.primitive = static_cast<uint32_t>(draw.primitive);
        c.primCount = counts.triangles;
        c.startIndex = startIndex;
        c.firstVertex = counts.firstVertex;
        c.minIndex = draw.minIndex;
        c.numVertices = counts.vertices;
        c.outVertexBase = g.vertexBase;
        c.outIndexBase = g.indexBase;
        std::memcpy(&c.surfaceOffsetBits, &draw.surfaceOffset, sizeof(float));

        Transition(list, vertexArena, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
        Transition(list, indexArena, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
        list->SetComputeRootSignature(GatherRootSignature());
        list->SetPipelineState(GatherPipeline());
        list->SetComputeRoot32BitConstants(0, sizeof(c) / 4, &c, 0);
        list->SetComputeRootShaderResourceView(1, pos.va);
        list->SetComputeRootShaderResourceView(2, nrm.va);
        list->SetComputeRootShaderResourceView(3, uv.va);
        list->SetComputeRootShaderResourceView(4, indexVa);
        list->SetComputeRootUnorderedAccessView(5, vertexArena.Va());
        list->SetComputeRootUnorderedAccessView(6, indexArena.Va());
        list->SetComputeRootShaderResourceView(7, bones.va);
        list->SetComputeRootShaderResourceView(8, weights.va);
        list->SetComputeRootShaderResourceView(9, palette);
        list->Dispatch((std::max(counts.vertices, counts.triangles) + 63) / 64, 1, 1);
        return true;
    }

    D3D12_RAYTRACING_GEOMETRY_DESC TriangleDesc(const Geometry& g)
    {
        D3D12_RAYTRACING_GEOMETRY_DESC desc{};
        desc.Type = D3D12_RAYTRACING_GEOMETRY_TYPE_TRIANGLES;
        desc.Flags = D3D12_RAYTRACING_GEOMETRY_FLAG_NONE;   // opacity comes from the instance flags
        desc.Triangles.VertexBuffer.StartAddress = vertexArena.Va() + static_cast<uint64_t>(g.vertexBase) * VertexStride;
        desc.Triangles.VertexBuffer.StrideInBytes = VertexStride;
        desc.Triangles.VertexFormat = DXGI_FORMAT_R32G32B32_FLOAT;
        desc.Triangles.VertexCount = g.vertexCount;
        desc.Triangles.IndexBuffer = indexArena.Va() + static_cast<uint64_t>(g.indexBase) * 4;
        desc.Triangles.IndexFormat = DXGI_FORMAT_R32_UINT;
        desc.Triangles.IndexCount = g.indexCount;
        return desc;
    }

    D3D12_BUILD_RAYTRACING_ACCELERATION_STRUCTURE_INPUTS BlasInputs(const D3D12_RAYTRACING_GEOMETRY_DESC* geometry, bool dynamic)
    {
        D3D12_BUILD_RAYTRACING_ACCELERATION_STRUCTURE_INPUTS inputs{};
        inputs.Type = D3D12_RAYTRACING_ACCELERATION_STRUCTURE_TYPE_BOTTOM_LEVEL;
        inputs.Flags = dynamic ? D3D12_RAYTRACING_ACCELERATION_STRUCTURE_BUILD_FLAG_PREFER_FAST_BUILD
                               : D3D12_RAYTRACING_ACCELERATION_STRUCTURE_BUILD_FLAG_PREFER_FAST_TRACE;
        inputs.NumDescs = 1;
        inputs.DescsLayout = D3D12_ELEMENTS_LAYOUT_ARRAY;
        inputs.pGeometryDescs = geometry;
        return inputs;
    }

    D3D12_GPU_VIRTUAL_ADDRESS AllocateStaticBlas(uint64_t size)
    {
        if (blasChunks.empty() || blasChunkUsed + size > blasChunks.back().size)
        {
            if (blasChunks.size() >= MaxBlasChunks)
                return 0;
            Buffer chunk;
            if (!CreateBuffer(chunk, std::max(BlasChunkSize, size), D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS,
                    "BLAS", D3D12_RESOURCE_STATE_RAYTRACING_ACCELERATION_STRUCTURE))
                return 0;
            blasChunks.push_back(chunk);
            blasChunkUsed = 0;
        }
        const D3D12_GPU_VIRTUAL_ADDRESS va = blasChunks.back().Va() + blasChunkUsed;
        blasChunkUsed += size;
        return va;
    }

    // A finely refined mesh needs more build scratch than the rest: the buffer is replaced by one that holds it. Builds
    // still queued read the new one (FlushBuilds), those already recorded the old one, released once they ran.
    bool GrowScratch(uint64_t need)
    {
        const uint64_t size = Align(need + need / 4, 1ull << 20);
        Release(scratch);
        if (!CreateBuffer(scratch, size, D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS, "BLAS scratch",
                D3D12_RESOURCE_STATE_UNORDERED_ACCESS))
            return false;
        spdlog::info("PathTracing: acceleration structure build scratch grown to {} MB", size >> 20);
        return true;
    }

    D3D12_GPU_VIRTUAL_ADDRESS AllocateReliefBlas(uint64_t size);

    // Reserves the acceleration structure's memory and queues its build: its address, 0 when there is no room
    D3D12_GPU_VIRTUAL_ADDRESS QueueBuild(const D3D12_RAYTRACING_GEOMETRY_DESC& geometry, bool dynamic, bool relief,
        const D3D12_RAYTRACING_ACCELERATION_STRUCTURE_PREBUILD_INFO* known, uint32_t primitives)
    {
        PendingBuild build{ geometry, dynamic, 0, 0 };
        D3D12_RAYTRACING_ACCELERATION_STRUCTURE_PREBUILD_INFO info{};
        if (known && known->ResultDataMaxSizeInBytes > 0)
        {
            info = *known;
        }
        else
        {
            const auto inputs = BlasInputs(&build.geometry, dynamic);
            Dev()->GetRaytracingAccelerationStructurePrebuildInfo(&inputs, &info);
        }

        const uint64_t size = Align(info.ResultDataMaxSizeInBytes, D3D12_RAYTRACING_ACCELERATION_STRUCTURE_BYTE_ALIGNMENT);
        build.scratchSize = Align(info.ScratchDataSizeInBytes, D3D12_RAYTRACING_ACCELERATION_STRUCTURE_BYTE_ALIGNMENT);
        if (size == 0 || (build.scratchSize > scratch.size && !GrowScratch(build.scratchSize)))
        {
            if (!logged.scratch)
                spdlog::warn("PathTracing: a mesh of {} primitives needs {} bytes of build scratch, skipped", primitives, build.scratchSize);
            logged.scratch = true;
            return 0;
        }

        if (dynamic)
        {
            Buffer& arena = dynamicBlas[Slot()];
            if (dynamicBlasUsed + size <= arena.size)
            {
                build.dest = arena.Va() + dynamicBlasUsed;
                dynamicBlasUsed += size;
            }
        }
        else
        {
            build.dest = relief ? AllocateReliefBlas(size) : AllocateStaticBlas(size);
        }

        if (!build.dest && relief)
            return 0;
        if (!build.dest)
        {
            if (!logged.blas)
                spdlog::warn("PathTracing: {} acceleration structure memory full, further meshes are not traced", dynamic ? "dynamic" : "static");
            logged.blas = true;
            return 0;
        }
        pending.push_back(build);
        return build.dest;
    }

    // Sets g.blas, 0 when the mesh is not traced
    bool QueueBlas(Geometry& g, bool dynamic, const D3D12_RAYTRACING_ACCELERATION_STRUCTURE_PREBUILD_INFO* known = nullptr)
    {
        g.blas = QueueBuild(TriangleDesc(g), dynamic, false, known, g.indexCount / 3);
        return g.blas != 0;
    }

    void FlushBuilds(List* list)
    {
        Transition(list, vertexArena, D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
        Transition(list, indexArena, D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);

        uint64_t scratchUsed = 0;
        for (auto& build : pending)
        {
            // Builds sharing scratch memory must not overlap
            if (scratchUsed + build.scratchSize > scratch.size)
            {
                UavBarrier(list);
                scratchUsed = 0;
            }
            D3D12_BUILD_RAYTRACING_ACCELERATION_STRUCTURE_DESC desc{};
            desc.DestAccelerationStructureData = build.dest;
            desc.Inputs = BlasInputs(&build.geometry, build.dynamic);
            desc.ScratchAccelerationStructureData = scratch.Va() + scratchUsed;
            list->BuildRaytracingAccelerationStructure(&desc, 0, nullptr);
            scratchUsed += build.scratchSize;
        }
        if (!pending.empty())
            UavBarrier(list);
        pending.clear();
    }

    bool GatherStatic(List* list, Unwrapper& unwrapper, const DrawPacket& draw, Geometry& g)
    {
        Counts counts;
        if (!CountDraw(draw, counts))
            return false;

        if (staticVertexUsed + counts.vertices > StaticVertices || staticIndexUsed + counts.triangles * 3 > StaticIndices)
        {
            if (!logged.arena)
                spdlog::warn("PathTracing: static geometry arena full ({} vertices, {} indices), further meshes are not traced",
                    staticVertexUsed, staticIndexUsed);
            logged.arena = true;
            return false;
        }

        g = { staticVertexUsed, counts.vertices, staticIndexUsed, counts.triangles * 3, 0 };
        if (!RecordGather(list, unwrapper, draw, counts, g) || !QueueBlas(g, false))
        {
            g.blas = 0;
            return false;
        }
        staticVertexUsed += counts.vertices;
        staticIndexUsed += counts.triangles * 3;
        return true;
    }

    // A loose replacement mesh's part (pt_loose_assets.cpp) in place of the original section: its vertices are in the
    // gathered layout already (position, normal, uv, in the mesh's local space) and its indices relative to its first
    // vertex, so both are copied into the static arenas as they are
    constexpr uint64_t MaxLoosePartBytes = 16ull << 20;

    bool GatherLooseMesh(List* list, const LooseMeshPart& part, Geometry& g)
    {
        const auto vertices = static_cast<uint32_t>(part.vertices->size() / 8);
        const auto indices = static_cast<uint32_t>(part.indices->size());
        const uint64_t vertexBytes = static_cast<uint64_t>(vertices) * VertexStride;
        const uint64_t indexBytes = static_cast<uint64_t>(indices) * 4;
        if (vertices == 0 || indices < 3 || vertexBytes + indexBytes > MaxLoosePartBytes)
            return false;
        if (staticVertexUsed + vertices > StaticVertices || staticIndexUsed + indices > StaticIndices)
        {
            if (!logged.arena)
                spdlog::warn("PathTracing: static geometry arena full ({} vertices, {} indices), further meshes are not traced",
                    staticVertexUsed, staticIndexUsed);
            logged.arena = true;
            return false;
        }
        D3D12_GPU_VIRTUAL_ADDRESS vertexVa = 0, indexVa = 0;
        uint8_t* vertexCopy = UploadSpace(vertexBytes, vertexVa);
        uint8_t* indexCopy = vertexCopy ? UploadSpace(indexBytes, indexVa) : nullptr;
        if (!indexCopy)
            return false;
        std::memcpy(vertexCopy, part.vertices->data(), static_cast<size_t>(vertexBytes));
        std::memcpy(indexCopy, part.indices->data(), static_cast<size_t>(indexBytes));

        g = { staticVertexUsed, vertices, staticIndexUsed, indices, 0 };
        Transition(list, vertexArena, D3D12_RESOURCE_STATE_COPY_DEST);
        Transition(list, indexArena, D3D12_RESOURCE_STATE_COPY_DEST);
        ID3D12Resource* uploadResource = nullptr;
        // The upload pages are buffers of their own: copy from the one each range lies in
        const auto pageOf = [](D3D12_GPU_VIRTUAL_ADDRESS va, uint64_t& offset) -> ID3D12Resource*
        {
            for (const Buffer& page : uploadPages[Slot()])
                if (page.resource && va >= page.Va() && va < page.Va() + page.size)
                {
                    offset = va - page.Va();
                    return page.resource;
                }
            return nullptr;
        };
        uint64_t vertexOffset = 0, indexOffset = 0;
        uploadResource = pageOf(vertexVa, vertexOffset);
        ID3D12Resource* indexResource = pageOf(indexVa, indexOffset);
        if (!uploadResource || !indexResource)
            return false;
        list->CopyBufferRegion(vertexArena.resource, static_cast<uint64_t>(g.vertexBase) * VertexStride, uploadResource,
            vertexOffset, vertexBytes);
        list->CopyBufferRegion(indexArena.resource, static_cast<uint64_t>(g.indexBase) * 4, indexResource, indexOffset, indexBytes);
        if (!QueueBlas(g, false))
        {
            g.blas = 0;
            return false;
        }
        staticVertexUsed += vertices;
        staticIndexUsed += indices;
        return true;
    }

    // ---- Real relief (Graphics.PathTracingDisplacement, relief.hlsli, displace.hlsl)
    // A static opaque mesh whose normal map shows depth (pt_relief_map.cpp: the heights that normal map gives, or its height
    // map fitted to it) is traced as that relief. Its triangles go into an acceleration structure of boxes (procedural
    // primitives), each holding the relief over its triangle, and the rays find the relief in them on a lattice of the
    // relief map's texels, a cell per PathTracingDisplacementPixels pixels of the traced image (relief.hlsli). Per mesh,
    // once: its block in the relief region of the vertex arena (a header, the boxes, the seams, the seam lines:
    // displace.hlsl), worked out on the GPU from the mesh as gathered, and the boxes' acceleration structure. Its
    // instances trace that (INST_FLAG_RELIEF), and with mask 0x80 a stand-in of the flat mesh for the rays that look at
    // triangles only (to a light's centre, the fog's, mirrors). The raster layers draw it flat, without the game's
    // parallax (pt::Raster::HasRelief).
    constexpr uint32_t ReliefBase            = StaticVertices + DynamicVertices * FramesInFlight;   // vertex units
    constexpr uint32_t ReliefUnits           = 2 * 1024 * 1024;   // of VertexStride bytes: 64 MB of blocks
    constexpr uint32_t ReliefHeaderBytes     = 16;                // displace.hlsl HEADER_BYTES
    constexpr uint32_t ReliefBoxBytes        = 24;                // BOX_BYTES: D3D12_RAYTRACING_AABB
    constexpr uint32_t ReliefSeamBytes       = 4;
    constexpr uint32_t ReliefLineBytes       = 12;                // per corner a neighbour's seam line (CornersCS)
    constexpr uint32_t MaxReliefTriangles    = 1u << 18;          // of a mesh
    constexpr uint32_t ReliefTableEntries    = 1u << 21;          // per table at most: a power of two over 6 x MaxReliefTriangles
    constexpr uint32_t DisplaceScratchBytes  = 2 * ReliefTableEntries * 4;
    constexpr uint32_t MaxDisplaceGroups     = 65535;             // thread groups of one dispatch (DisplaceDispatch)
    constexpr uint32_t MaxReliefStandIns     = 4096;              // after the frame's instances in the TLAS
    constexpr uint64_t MaxReliefBlasBytes    = 1ull << 30;        // acceleration structures of the boxes
    // ...or with virtual geometry of its sections' triangles: about 110 bytes a triangle (RDNA4, fast trace)
    uint64_t ReliefBlasLimit()
    {
        return VirtualGeometryEnabled() ? std::max<uint64_t>(MaxReliefBlasBytes, VirtualGeometryTriangles() * 128ull) : MaxReliefBlasBytes;
    }
    constexpr uint64_t ReliefBlasChunkBytes  = 64ull << 20;       // they are placed in buffers of this size, made as needed
    constexpr uint64_t ReliefBlasUnit        = D3D12_RAYTRACING_ACCELERATION_STRUCTURE_BYTE_ALIGNMENT;
    constexpr uint32_t ReliefBuildsPerFrame  = 8;
    constexpr uint64_t ReliefBuildTriangles  = 1ull << 20;        // per frame, past it only the first mesh
    constexpr float    ReliefDepth           = 1.0f;              // of the depth the normal map shows; the level's ReliefDepth
    constexpr uint32_t ReliefLinkEntries     = 1u << 18;          // the level's open edges (displace.hlsl LinkCS), a power of two
    constexpr uint32_t ReliefLinkBytes       = 96;                // LINK_BYTES
    static_assert((ReliefBase * VertexStride + ReliefHeaderBytes) % 8 == 0, "D3D12_RAYTRACING_AABB_BYTE_ALIGNMENT");

    // Root constants of displace.hlsl
    struct DisplaceConstants
    {
        uint32_t baseVertex, baseIndex, triangles, threadBase;
        uint32_t edgeMask, cornerMask, cornerOffset, packedNormal;
        uint32_t block, texWidth, texHeight;
        float    floorHeight, depth;
        uint32_t mapSlot, linkMask, pad0;
        float    rowU[4], rowV[4];
        float    world[3][4];   // object to world rows
    };
    static_assert(sizeof(DisplaceConstants) == 36 * 4);

    // First fit over a region: a range per mesh
    struct RangeAllocator
    {
        std::map<uint32_t, uint32_t> free;   // first -> count
        uint32_t used = 0;

        void Reset(uint32_t size)
        {
            free.clear();
            used = 0;
            if (size)
                free[0] = size;
        }
        bool Allocate(uint32_t count, uint32_t& first)
        {
            for (auto it = free.begin(); it != free.end(); ++it)
            {
                if (it->second < count)
                    continue;
                first = it->first;
                const uint32_t rest = it->second - count;
                free.erase(it);
                if (rest)
                    free[first + count] = rest;
                used += count;
                return true;
            }
            return false;
        }
        void Free(uint32_t first, uint32_t count)
        {
            if (count == 0)
                return;
            used -= count;
            auto next = free.lower_bound(first);
            if (next != free.end() && first + count == next->first)
            {
                count += next->second;
                next = free.erase(next);
            }
            if (next != free.begin())
            {
                const auto previous = std::prev(next);
                if (previous->first + previous->second == first)
                {
                    previous->second += count;
                    return;
                }
            }
            free[first] = count;
        }
    };

    // A mesh's acceleration structure: ReliefBlasUnit units of one of the chunks
    struct BlasRange
    {
        uint32_t chunk = 0, first = 0, count = 0;   // count 0: none
    };

    enum class ReliefState { Waiting, Ready, None };
    struct ReliefMesh
    {
        ReliefState state = ReliefState::Waiting;
        std::string materialName;
        uint32_t    triangles = 0;
        uint32_t    first = 0, units = 0;               // its block in the relief region
        ReliefMap   map;                                // the relief map it was worked out with
        D3D12_GPU_VIRTUAL_ADDRESS blas = 0;
        BlasRange   blasRange;

        uint32_t Block() const { return (ReliefBase + first) * VertexStride; }   // bytes into the vertex arena
    };
    std::unordered_map<uint64_t, ReliefMesh> reliefMeshes;
    std::unordered_set<uint64_t> reliefKeys;             // instances traced as relief by the last SceneBuild
    uint32_t boxReliefs = 0;                              // of them, traced in their boxes (not virtual geometry) this build
    Buffer displaceScratch;
    Buffer reliefLinks;                                  // the level's open edges (displace.hlsl LinkCS)
    bool   reliefLinksClear = true;                      // cleared at the level's first relief build
    RangeAllocator reliefRanges;
    std::vector<Buffer> reliefBlasChunks;                // made as the relief needs them, kept to the level's end
    std::vector<RangeAllocator> reliefBlasRanges;        // per chunk, in ReliefBlasUnit
    BlasRange reliefBlasNew;                             // made by AllocateReliefBlas, taken by BuildRelief
    uint64_t reliefBlasBytes = 0;
    float reliefDepth = -1.0f;                           // the level's ReliefDepth, read at its first relief: one for all its meshes
    uint32_t reliefMeshesBuilt = 0;
    std::unordered_set<std::string> reliefStatusLogged;  // LooseLog: material|status, once each (WriteInstance)
    uint64_t reliefTrianglesBuilt = 0;
    uint32_t reliefInstancesLogged = 0;
    uint64_t reliefLogFrame = 0;
    bool     reliefFullLogged = false;
    std::unordered_set<std::string> noReliefLogged;

    void FreeReliefBlas(const BlasRange& range)
    {
        if (range.count == 0)
            return;
        reliefBlasRanges[range.chunk].Free(range.first, range.count);
        reliefBlasBytes -= static_cast<uint64_t>(range.count) * ReliefBlasUnit;
    }

    // A range of the chunks, a new chunk when none has room: creating a buffer per build stalls the frame
    D3D12_GPU_VIRTUAL_ADDRESS AllocateReliefBlas(uint64_t size)
    {
        // Left by a build that did not go ahead
        FreeReliefBlas(std::exchange(reliefBlasNew, BlasRange{}));
        const auto units = static_cast<uint32_t>((size + ReliefBlasUnit - 1) / ReliefBlasUnit);
        if (reliefBlasBytes + static_cast<uint64_t>(units) * ReliefBlasUnit > ReliefBlasLimit())
            return 0;
        uint32_t chunk = 0, first = 0;
        while (chunk < reliefBlasRanges.size() && !reliefBlasRanges[chunk].Allocate(units, first))
            ++chunk;
        if (chunk == reliefBlasRanges.size())
        {
            if (reliefBlasChunks.size() >= ReliefBlasLimit() / ReliefBlasChunkBytes + 2)
                return 0;
            const uint64_t bytes = std::max(ReliefBlasChunkBytes, static_cast<uint64_t>(units) * ReliefBlasUnit);
            Buffer buffer;
            if (!CreateBuffer(buffer, bytes, D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS,
                    "relief BLAS", D3D12_RESOURCE_STATE_RAYTRACING_ACCELERATION_STRUCTURE))
                return 0;
            reliefBlasChunks.push_back(buffer);
            reliefBlasRanges.emplace_back().Reset(static_cast<uint32_t>(bytes / ReliefBlasUnit));
            reliefBlasRanges.back().Allocate(units, first);
        }
        reliefBlasNew = { chunk, first, units };
        reliefBlasBytes += static_cast<uint64_t>(units) * ReliefBlasUnit;
        return reliefBlasChunks[chunk].Va() + static_cast<uint64_t>(first) * ReliefBlasUnit;
    }

    // A lamp's glowing surface, which casts no shadow (WriteInstance). A dim unlit one (a far building the game draws
    // unlit) is no lamp.
    bool Glowing(const Instance& inst)
    {
        return (inst.emissive.x + inst.emissive.y + inst.emissive.z) > 0.05f || inst.emissiveMaskScale > 0.01f ||
            (inst.unlit && std::max({ inst.unlitColour.x, inst.unlitColour.y, inst.unlitColour.z }) >= 0.5f);
    }

    // ---- Loose assets (pt_loose_assets.cpp, docs/LooseAssetLoader.md)

    // The loose PBR set an instance is traced with in place of the game's maps: its replacement mesh's material, or the set
    // named after its base texture. Glass, water, facades and the sky zone keep the game's; mirrors too unless shaded as
    // PBR (LooseShading = pbr), which has a variant of the reflection material.
    const LooseMaterial* LooseFor(const Instance& inst)
    {
        if (inst.geometry.looseMaterial)
            return LooseById(inst.geometry.looseMaterial);
        if (!LooseTexturesOn() || inst.translucent || inst.facade || inst.sky || (inst.mirror && !LooseShading().pbr))
            return nullptr;
        return LooseByTexture(inst.albedo);
    }

    // The maps an instance's relief comes from and how its uvs place them: the game's normal and height map, or a loose
    // set's (keys that stand for them, pt_relief_map.cpp EnsureReliefMapFrom), which lie over the uvs as its base colour
    struct ReliefMaps
    {
        IDirect3DBaseTexture9* normal = nullptr;
        IDirect3DBaseTexture9* height = nullptr;
        const LooseMaterial* loose = nullptr;
        Float4 rowU{ 1, 0, 0, 0 }, rowV{ 0, 1, 0, 0 };
    };

    ReliefMaps ReliefMapsOf(const Instance& inst)
    {
        const LooseMaterial* loose = LooseFor(inst);
        if (loose && (loose->normal != NoTexture || loose->fromMesh))
        {
            // Its normal map without a height map: flat, as the game's are
            if (!LooseReliefOn() || !loose->reliefNormalKey || !loose->reliefHeightKey)
                return {};
            ReliefMaps m;
            m.normal = static_cast<IDirect3DBaseTexture9*>(const_cast<void*>(loose->reliefNormalKey));
            m.height = static_cast<IDirect3DBaseTexture9*>(const_cast<void*>(loose->reliefHeightKey));
            m.loose = loose;
            if (!inst.geometry.looseMesh)
            {
                m.rowU = inst.uvRowU;
                m.rowV = inst.uvRowV;
            }
            return m;
        }
        // A replacement mesh's uvs are not the original's; a set still loading may bring maps of its own
        if (inst.geometry.looseMesh || (!inst.translucent && LooseStateOf(inst.albedo) == LooseState::Pending))
            return {};
        return { inst.normalMap, inst.heightMap, nullptr, inst.normalUvRowU, inst.normalUvRowV };
    }

    // Why an instance with a normal map is not traced as its relief; nullptr when it can be
    const char* NoRelief(const Instance& inst)
    {
        if (inst.geometry.blas == 0 || inst.geometry.indexCount < 3)
            return "no traced mesh";
        if (inst.geometry.vertexBase >= StaticVertices)
            return "a dynamic mesh";
        if (inst.geometry.indexCount / 3 > MaxReliefTriangles)
            return "over 262144 triangles";
        if (inst.translucent)
            return "translucent";
        if (inst.masked)
            return "alpha-tested";
        if (inst.decal)
            return "a decal";
        if (inst.mirror)
            return "a mirror";
        if (inst.sky)
            return "in the sky zone";
        if (inst.facade)
            return "a window facade";
        if (inst.materialType == 1)
            return "skinned";
        if (inst.normalUvFromPosition && !LooseFor(inst))   // a loose set lies over the uvs
            return "its normal map placed by position";
        if (Glowing(inst))
            return "glowing";
        if (const MaterialOverride* ov = MaterialOverrides::Find(inst.materialHash))
        {
            if (ov->alphaMode == 1)
                return "alpha-tested by its override";
            if (ov->normalStrength <= 0.01f)
                return "its override flattens its normal map";
        }
        return nullptr;
    }

    // One relief mesh per mesh, normal map, height map and normal map placement
    uint64_t ReliefKey(const Instance& inst)
    {
        uint64_t h = 1469598103934665603ull;
        const auto mix = [&](uint64_t v)
        {
            h ^= v;
            h *= 1099511628211ull;
            h ^= h >> 29;
        };
        const auto bits = [](float f)
        {
            uint32_t b;
            std::memcpy(&b, &f, sizeof(b));
            return b;
        };
        const ReliefMaps maps = ReliefMapsOf(inst);
        mix(inst.geometry.vertexBase);
        mix(inst.geometry.indexBase);
        mix(reinterpret_cast<uintptr_t>(maps.normal));
        mix(reinterpret_cast<uintptr_t>(maps.height));
        mix(inst.vertexColour ? 1u : 0u);
        for (const Float4* row : { &maps.rowU, &maps.rowV })
        {
            mix(bits(row->x) | (static_cast<uint64_t>(bits(row->y)) << 32));
            mix(bits(row->z) | (static_cast<uint64_t>(bits(row->w)) << 32));
        }
        return h;
    }

    // The instance's relief, built, and the map it reads (the one it was built with: a texture freed and another made
    // in its place leaves it flat)
    const ReliefMesh* ReliefFor(const Instance& inst)
    {
        if (!DisplacementEnabled())
            return nullptr;
        const ReliefMaps maps = ReliefMapsOf(inst);
        if (!maps.normal || NoRelief(inst))
            return nullptr;
        const auto it = reliefMeshes.find(ReliefKey(inst));
        if (it == reliefMeshes.end() || it->second.state != ReliefState::Ready)
            return nullptr;
        const ReliefMap map = FindReliefMap(maps.normal, maps.height);
        const ReliefMap& built = it->second.map;
        return map.slot == built.slot && map.width == built.width && map.height == built.height &&
            map.floorHeight == built.floorHeight ? &it->second : nullptr;
    }

    // Why a drawn instance is or is not traced as relief, for LooseLog (WriteInstance)
    std::string ReliefStatus(const Instance& inst, bool standInsFull)
    {
        if (!DisplacementEnabled())
            return "relief off (PathTracingDisplacement = 0)";
        const ReliefMaps maps = ReliefMapsOf(inst);
        const LooseMaterial* loose = LooseFor(inst);
        if (!maps.normal || !maps.height)
            return loose ? (loose->reliefNormalKey ? "its set's relief maps are off (LooseRelief = 0)" : "its set has no normal and height files")
                : LooseStateOf(inst.albedo) == LooseState::Pending ? "its set is still loading"
                : !maps.normal ? "no set, no normal map" : "no set, the game gives no height map";
        if (const char* why = NoRelief(inst))
            return why;
        const auto it = reliefMeshes.find(ReliefKey(inst));
        if (it == reliefMeshes.end())
            return "its relief mesh is not asked for yet";
        if (it->second.state != ReliefState::Ready)
            return "its relief mesh is not built yet";
        const ReliefMap map = FindReliefMap(maps.normal, maps.height);
        if (map.slot == NoTexture)
            return "its relief map is none (see its 'relief of' line)";
        if (standInsFull)
            return "the relief stand-ins are used up";
        return ReliefFor(inst) ? "traced as relief" : "its relief map changed since its mesh was built";
    }

    // One thread per item, in slices of MaxDisplaceGroups groups: a big mesh has more edges than one dispatch reaches.
    // The slices write apart, so only the last needs the barrier.
    void DisplaceDispatch(List* list, DisplacePass pass, DisplaceConstants c, uint64_t threads)
    {
        list->SetPipelineState(DisplacePipeline(pass));
        for (uint64_t first = 0; first < threads; first += MaxDisplaceGroups * 64ull)
        {
            c.threadBase = static_cast<uint32_t>(first);
            list->SetComputeRoot32BitConstants(0, sizeof(c) / 4, &c, 0);
            list->Dispatch(static_cast<uint32_t>(std::min<uint64_t>((threads - first + 63) / 64, MaxDisplaceGroups)), 1, 1);
        }
        UavBarrier(list);
    }

    // The mesh's block and the build of its boxes' acceleration structure; false when there is no room
    bool BuildRelief(List* list, ReliefMesh& m, const Instance& inst, const ReliefMap& map)
    {
        const uint32_t triangles = inst.geometry.indexCount / 3;
        const uint64_t bytes = ReliefHeaderBytes + static_cast<uint64_t>(triangles) * (ReliefBoxBytes + ReliefSeamBytes + ReliefLineBytes);
        const auto units = static_cast<uint32_t>((bytes + VertexStride - 1) / VertexStride);
        if (!reliefRanges.Allocate(units, m.first))
            return false;
        m.units = units;
        m.triangles = triangles;
        m.map = map;

        uint32_t entries = 1024;
        while (entries < 6u * triangles)
            entries <<= 1;
        DisplaceConstants c{};
        c.baseVertex = inst.geometry.vertexBase;
        c.baseIndex = inst.geometry.indexBase;
        c.triangles = triangles;
        c.edgeMask = entries - 1;
        c.cornerMask = entries - 1;
        c.cornerOffset = entries * 4;
        c.packedNormal = inst.vertexColour ? 1u : 0u;
        c.block = m.Block();
        c.texWidth = map.width;
        c.texHeight = map.height;
        c.floorHeight = map.floorHeight;
        if (reliefDepth < 0.0f)
        {
            reliefDepth = std::clamp(LevelSettings::Float("ReliefDepth").value_or(ReliefDepth), 0.1f, 10.0f);
            spdlog::info("PathTracing: relief depth {:.2f}", reliefDepth);
        }
        c.depth = reliefDepth;
        const ReliefMaps maps = ReliefMapsOf(inst);
        c.rowU[0] = maps.rowU.x; c.rowU[1] = maps.rowU.y; c.rowU[2] = maps.rowU.z; c.rowU[3] = maps.rowU.w;
        c.rowV[0] = maps.rowV.x; c.rowV[1] = maps.rowV.y; c.rowV[2] = maps.rowV.z; c.rowV[3] = maps.rowV.w;
        c.mapSlot = map.slot;
        c.linkMask = ReliefLinkEntries - 1;
        for (int row = 0; row < 3; ++row)
            for (int column = 0; column < 4; ++column)
                c.world[row][column] = inst.localToWorld.m[column][row];   // row vectors: world = p * localToWorld
        // The scale first: the seams take the triangles too stretched for it out of the relief (displace.hlsl Stretched)
        list->SetPipelineState(DisplacePipeline(DisplacePass::Scale));
        list->SetComputeRoot32BitConstants(0, sizeof(c) / 4, &c, 0);
        list->Dispatch(1, 1, 1);
        UavBarrier(list);
        DisplaceDispatch(list, DisplacePass::Clear, c, 2ull * entries + triangles);
        DisplaceDispatch(list, DisplacePass::Insert, c, triangles * 3ull);
        DisplaceDispatch(list, DisplacePass::Classify, c, triangles * 3ull);
        DisplaceDispatch(list, DisplacePass::Corners, c, triangles);
        DisplaceDispatch(list, DisplacePass::Bounds, c, triangles);

        // Virtual geometry traces the mesh as diced triangles (UpdateVirtualGeometry): its block only, for the bake and
        // the shading, no boxes
        if (VirtualGeometryEnabled())
        {
            m.blas = 0;
            m.blasRange = {};
            DisplaceDispatch(list, DisplacePass::Link, c, triangles * 3ull);
            return true;
        }
        D3D12_RAYTRACING_GEOMETRY_DESC desc{};
        desc.Type = D3D12_RAYTRACING_GEOMETRY_TYPE_PROCEDURAL_PRIMITIVE_AABBS;
        desc.Flags = D3D12_RAYTRACING_GEOMETRY_FLAG_NONE;   // opacity comes from the instance flags
        desc.AABBs.AABBCount = triangles;
        desc.AABBs.AABBs.StartAddress = vertexArena.Va() + m.Block() + ReliefHeaderBytes;
        desc.AABBs.AABBs.StrideInBytes = ReliefBoxBytes;
        m.blas = QueueBuild(desc, false, true, nullptr, triangles);
        if (!m.blas)
        {
            reliefRanges.Free(m.first, m.units);
            m.units = 0;
            return false;
        }
        m.blasRange = std::exchange(reliefBlasNew, BlasRange{});
        // Built: its open edges meet those of the meshes built before it
        DisplaceDispatch(list, DisplacePass::Link, c, triangles * 3ull);
        return true;
    }

    // The relief maps and meshes of this frame's instances and the remembered ones: those not built yet, a few a frame
    void UpdateRelief(List* list, const std::vector<Instance>& instances)
    {
        if (!DisplacementEnabled() || !displaceScratch.resource)
            return;
        std::vector<std::pair<uint64_t, const Instance*>> waiting;
        const auto visit = [&](const Instance& inst)
        {
            const ReliefMaps maps = ReliefMapsOf(inst);
            if (!maps.normal || !maps.height)
            {
                // relief only from a height map; with LooseLog, once per material, why there is none
                if (LooseLogOn() && noReliefLogged.insert(inst.materialName + "|maps").second)
                {
                    const LooseMaterial* l = LooseFor(inst);
                    const char* set = l ? (l->reliefNormalKey ? "set with relief maps, relief off" : "set without normal and height files")
                        : LooseStateOf(inst.albedo) == LooseState::Pending ? "set still loading"
                        : LooseByTexture(inst.albedo) ? "set not used here (translucent, facade, sky)" : "no set";
                    spdlog::info("PathTracing: {} has no relief maps: {}; game normal {}, game height {}, {} triangles",
                        inst.materialName, set, inst.normalMap ? "yes" : "no", inst.heightMap ? "yes" : "no",
                        inst.geometry.indexCount / 3);
                }
                return;
            }
            if (const char* why = NoRelief(inst))
            {
                if (noReliefLogged.insert(inst.materialName + '|' + why).second)
                    spdlog::info("PathTracing: {} is not traced as relief: {} ({} triangles)", inst.materialName, why,
                        inst.geometry.indexCount / 3);
                return;
            }
            if (maps.loose)
                EnsureReliefMapFrom(maps.normal, maps.height, maps.loose->reliefReader, maps.loose->name);
            else
                EnsureReliefMap(maps.normal, maps.height, inst.materialName);
            if (FindReliefMap(maps.normal, maps.height).slot == NoTexture)
                return;
            const uint64_t key = ReliefKey(inst);
            const auto [it, fresh] = reliefMeshes.try_emplace(key);
            if (fresh)
            {
                it->second.materialName = inst.materialName;
                waiting.push_back({ key, &inst });
            }
        };
        for (const auto& inst : instances)
            visit(inst);
        for (const auto& inst : worldInstances)
            visit(inst);

        bool bound = false;
        uint32_t builds = 0;
        uint64_t built = 0;
        for (const auto& [key, inst] : waiting)
        {
            const uint32_t triangles = inst->geometry.indexCount / 3;
            if (builds == ReliefBuildsPerFrame || (builds > 0 && built + triangles > ReliefBuildTriangles))
            {
                reliefMeshes.erase(key);   // next frame: seen again as new
                continue;
            }
            ReliefMesh* m = &reliefMeshes[key];
            if (!bound)
            {
                bound = true;
                Transition(list, vertexArena, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
                Transition(list, indexArena, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
                UavBarrier(list);
                list->SetComputeRootSignature(DisplaceRootSignature());
                list->SetComputeRootUnorderedAccessView(1, vertexArena.Va());
                list->SetComputeRootUnorderedAccessView(2, indexArena.Va());
                list->SetComputeRootUnorderedAccessView(3, displaceScratch.Va());
                list->SetComputeRootUnorderedAccessView(4, reliefLinks.Va());
                if (std::exchange(reliefLinksClear, false))
                {
                    DisplaceConstants clear{};
                    clear.linkMask = ReliefLinkEntries - 1;
                    DisplaceDispatch(list, DisplacePass::LinkClear, clear, static_cast<uint64_t>(ReliefLinkEntries) * (ReliefLinkBytes / 4));
                }
            }
            const ReliefMaps maps = ReliefMapsOf(*inst);
            if (!BuildRelief(list, *m, *inst, FindReliefMap(maps.normal, maps.height)))
            {
                m->state = ReliefState::None;
                if (!std::exchange(reliefFullLogged, true))
                    spdlog::warn("PathTracing: relief memory full ({} meshes, {} MB of acceleration structures); further meshes stay flat",
                        reliefMeshesBuilt, reliefBlasBytes >> 20);
                continue;
            }
            m->state = ReliefState::Ready;
            ++builds;
            built += triangles;
            ++reliefMeshesBuilt;
            reliefTrianglesBuilt += triangles;
        }
        // Once the meshes waiting are all built
        if (builds > 0 && builds == waiting.size())
            spdlog::info("PathTracing: relief of {} meshes, {} triangles, {} MB of blocks, {} MB of acceleration structures",
                reliefMeshesBuilt, reliefTrianglesBuilt, (static_cast<uint64_t>(reliefRanges.used) * VertexStride) >> 20,
                reliefBlasBytes >> 20);
    }

    // ---- Virtual geometry (Graphics.PathTracingVirtualGeometry, pt_vg.hpp, vg.hlsl)
    // The relief meshes traced as real triangles instead of boxes. Once the level's relief meshes are built (no build for
    // VgQuietFrames frames), the new ones are read back from the arenas (vertices, indices, the relief header and seams),
    // and a worker thread bakes them (pt_vg_bake.cpp) or takes them from the level's cache file; the level's first batch
    // holds the game behind a progress screen (VirtualGeometryHolding, pt_capture.cpp). The baked meshes go into vgData a
    // few MB a frame. Per place of a mesh (an instance) its sections are diced (vg.hlsl) as fine as their distance asks,
    // each into its own acceleration structure with the place's transform and record; a section is diced again when its
    // distance has moved its detail by more than an octave (no popping between builds: the step is half the pixels).
    // Edges two sections share keep the factor they were built with while one of them is not rebuilt, so they meet without
    // cracks. A place is traced as relief once all its sections are built, until then flat. Its sections follow the
    // stand-ins in the TLAS; the VG table of the light grid buffer (VG_TABLE_BASE) gives per section its vertices, indices
    // and parents (pt_shared.hlsli VgResolve).
    constexpr uint32_t VgVertexBytes       = 20;                    // vg.hlsl VG_VERTEX_BYTES
    constexpr uint32_t VgTableBase         = MaxGridWords + ReceiverWords;
    static_assert(VgTableBase == 617856, "VG_TABLE_BASE in pt_shared.hlsli");
    constexpr uint32_t MaxVgSections       = 16384;                 // TLAS entries after the stand-ins
    constexpr uint32_t VgTableWords        = 1 + 3 * MaxVgSections;
    constexpr uint64_t VgDataBytes         = 384ull << 20;          // the baked meshes on the GPU (Bank: 200 MB); GPU only, no address space
    constexpr uint32_t VgDataUnit          = 256;
    constexpr uint64_t VgUploadPerFrame    = 4ull << 20;
    constexpr uint32_t VgVertexUnit        = 64;                    // vertices
    constexpr uint32_t VgIndexUnit         = 256;                   // words
    constexpr uint64_t MaxVgReadbackBytes  = 64ull << 20;           // a batch's sources: address space of the 32-bit game
    constexpr uint32_t VgQuietFrames       = 30;
    constexpr uint32_t VgSectionsPerFrame  = 64;
    constexpr uint64_t VgSeenFrames        = 30;   // a section the camera saw stays seen this long (frames)
    // A seen section's patches out of the view's cone (beside and behind the camera, what only the bounces, shadows and
    // reflections meet): triangles this many times as wide, a quarter of them. The section is built again when one of
    // them comes into the cone, or when VgOutPatchesStale of its fine ones have left it.
    constexpr float    VgOutPatch          = 2.0f;
    constexpr uint32_t VgOutPatchesStale   = 8;
    constexpr uint64_t VgTrianglesPerFrame = 2ull << 20;            // diced a frame, about
    // The room a build may fill: a section made coarser may take all of it (its old geometry stays until the new one is
    // built, so it needs room on top), one finer or not built yet only this share, one in no view a smaller share; the
    // rest is kept for the coarser ones
    constexpr double   VgRoomInView        = 0.90;
    constexpr double   VgRoomHidden        = 0.80;
    constexpr uint32_t VgEvictionsPerFrame = 4;    // places out of view given up a frame for those in view
    constexpr uint32_t VgMaxLog            = 8;                     // N 256 at most (BakeSettings::patchTexels)
    constexpr uint32_t VgJobBytes          = 80;                    // vg.hlsl JOB_BYTES
    constexpr uint32_t VgJobWords          = VgJobBytes / 4;
    // A patch near the camera diced as M x M pieces (vg.hlsl PIECE_*, VgPlan), each as its own distance asks
    constexpr uint32_t VgMaxPieceLog       = 3;                     // M 8 at most (vg.hlsl: the cell's i, j in 3 bits)
    constexpr uint32_t VgPieceFromLog      = 3;                     // a patch diced into 8 segments a side or more is tried in pieces
    constexpr uint64_t VgPieceCost         = 32;                    // a job's cost in triangles (its idle lanes, its upload)
    constexpr uint32_t VgPieceDown         = 256;                   // vg.hlsl PIECE_DOWN
    constexpr uint32_t VgPieceNoGrid       = 512;                   // vg.hlsl PIECE_NO_GRID
    constexpr uint32_t VgPieceNoCurtain    = 1024;                  // vg.hlsl PIECE_NO_CURTAIN
    constexpr uint32_t MaxVgGroups         = 65535;
    constexpr uint64_t VgVertexStart       = static_cast<uint64_t>(ReliefBase + ReliefUnits) * VertexStride;   // bytes
    constexpr uint32_t VgIndexStart        = StaticIndices + DynamicIndices * FramesInFlight;                  // words
    static_assert(VgVertexStart % 16 == 0 && VgVertexStart + 24ull * 1000000 * VgVertexBytes < (1ull << 32), "VG vertices: 32-bit byte offsets");

    uint32_t VgVertexCapacity() { return VirtualGeometryTriangles(); }        // vertices
    uint32_t VgIndexCapacity() { return VirtualGeometryTriangles() * 4u; }    // words: three indices and a parent a triangle

    struct VgMeshGpu
    {
        std::shared_ptr<const vg::Mesh> mesh;
        std::vector<uint32_t> patchSection;   // per patch its section
        std::vector<float>    sectionLength;  // per section its longest patch, object units
        std::vector<float>    sectionLength2; // ...the sum of its patches' lengths squared (its triangles, about, at a length
        std::vector<float>    sectionTexels2; // a triangle), and of their texels squared (its most triangles)
        bool                  smooth = false; // some of its patches bulge (PN)
        // Its parents' edges no other parent shares (by corner: a hard edge of the mesh too), the ones another relief can
        // meet (VgPartners); `curtain`: a curtain hangs from it (not a bridge), so a partner turns it into a joining strip
        struct OpenEdge { uint32_t parent; uint32_t lo, hi, third; uint8_t k; bool curtain; };
        std::vector<OpenEdge> openEdges;
        std::unordered_map<uint32_t, std::vector<uint32_t>> cornerParents;   // corner -> the relief parents on it
        bool                  openEdgesBuilt = false;
        std::vector<uint8_t>  bytes;          // its corners then its patches, until uploaded
        uint32_t first = 0, units = 0;        // its range of vgData, in VgDataUnit
        uint64_t uploaded = 0;
        bool     ready = false;

        uint32_t CornerAt() const { return first * VgDataUnit; }
        uint32_t PatchAt() const { return CornerAt() + static_cast<uint32_t>(mesh->corners.size() * sizeof(vg::Corner)); }
    };

    struct VgSection
    {
        uint32_t vertexFirst = 0, vertexUnits = 0;   // VgVertexUnit of the VG vertex region
        uint32_t indexFirst = 0, indexUnits = 0;     // VgIndexUnit of the VG index region
        uint32_t vertices = 0, triangles = 0;
        D3D12_GPU_VIRTUAL_ADDRESS blas = 0;
        BlasRange blasRange;
        float    level = 0.0f;                       // log2 of the world units a pixel step spanned at its build
        float    bias = 0.0f;                        // vgBias at its build: a step of it builds every section again
        uint32_t partnerGen = 0;                     // its place's partnerGen at its build: a change builds it again
        uint64_t coarse = 0;                         // seen: per patch (bit k) built out of the view's cone (VgOutPatch)
        uint32_t trianglesCoarse = 0;                // ...their triangles (the overlay)
        uint32_t jobs = 0, finest = 0;               // its jobs (pieces) and its finest piece's N (log2), for the log

        uint32_t VertexBytes() const { return static_cast<uint32_t>(VgVertexStart + static_cast<uint64_t>(vertexFirst) * VgVertexUnit * VgVertexBytes); }
        uint32_t IndexWords() const { return VgIndexStart + indexFirst * VgIndexUnit; }
    };

    struct VgPlace
    {
        uint64_t meshKey = 0;
        std::vector<VgSection> sections;
        std::vector<uint8_t>   edgeLog;      // per edge the log2 of its factor as built, 0xFF: not built yet
        std::vector<uint8_t>   rebuilding;   // per section: chosen this frame
        std::vector<uint64_t>  seen;         // per section: the last frame a primary ray met it (VgSeen), 0 never
        uint32_t built = 0;
        uint64_t lastFrame = 0;
        bool     active = false;      // near enough that a patch is diced finer than a triangle
        bool     inView = false;      // this frame a section of it in the view's cone (VgUpdate's viewFactor under 8)
        // It follows a mesh that moves (its instanceKey holds its transform: a new key a frame, VgFollowMoved). Out of the
        // seam search while it moves (its seams move with it), back in once it has stood still VgStillFrames
        bool     moving = false;
        uint64_t movedFrame = 0;
        float    distance = 0.0f;     // this frame its nearest section's distance
        // The reliefs its seams meet (VgPartners): its open edges in world space, in the level's edge grid; per parent
        // its partner records (vg.hlsl Partner), rebuilt when a place comes or goes beside it
        struct WorldEdge
        {
            Float3   a, b;            // the edge's lower and higher corner (by id), world
            Float3   da, db;          // there a texel of height's displacement, world
            float    ua[2], ub[2];    // the relief map's coordinates there
            Float3   facing, inward;  // the parent's face (to its vertex normals' side), and from the edge into it
            float    texelsPerUnit;   // of the relief map along the edge
            float    floorHeight;     // its relief's lowest height, texels
            uint32_t lo, hi;          // the edge's corners (ids in its mesh)
            uint32_t slot;            // the relief map
            uint32_t parent;
            uint8_t  k;
            bool     curtain;
            mutable uint32_t stamp = 0;   // VgPartners: met already for this edge
        };
        std::vector<WorldEdge> worldEdges;
        std::vector<uint64_t>  gridCells;
        bool     indexed = false;
        uint64_t indexKey = 0;        // the mesh (ReliefKey) it was indexed with
        bool     partnersDirty = false;
        uint32_t partnerGen = 0;
        uint64_t partnerHash = 0;
        Float4x4 toWorld{}, toObject{};
        std::vector<uint32_t> partnerWords;   // PARTNER_BYTES / 4 a record, sorted by parent
        std::unordered_map<uint32_t, std::pair<uint32_t, uint32_t>> partnerOf;   // parent -> first record, count

        bool Complete() const { return !sections.empty() && built == sections.size(); }
    };
    std::unordered_map<uint64_t, std::vector<std::pair<uint64_t, uint32_t>>> vgEdgeGrid;   // cell -> (place, world edge)
    // A moved place's old keys -> its key and the frame it moved, for the seen words read back a few frames late (VgSeen)
    std::unordered_map<uint64_t, std::pair<uint64_t, uint64_t>> vgMovedTo;
    constexpr uint64_t VgStillFrames = 60;
    uint64_t vgMovedLogged = 0;
    uint32_t vgPartnerStamp = 0;

    struct VgRetired
    {
        uint64_t  frame;
        uint32_t  vertexFirst, vertexUnits, indexFirst, indexUnits;
        BlasRange blas;
    };

    struct VgRequest
    {
        uint64_t key = 0;
        uint64_t vertexAt = 0, indexAt = 0, headerAt = 0, seamAt = 0;   // bytes into the readback
        uint32_t vertexCount = 0, indexCount = 0;
        bool     packed = false;
        vg::Source source;
    };

    // A batch of meshes for the worker
    struct VgBatch
    {
        std::vector<vg::Source> sources;
        std::vector<uint64_t>   keys;
        std::vector<std::shared_ptr<vg::Mesh>> results;
        std::atomic<bool> finished{ false };
    };

    struct VgDraw
    {
        D3D12_RAYTRACING_INSTANCE_DESC desc;
        uint32_t vertexBytes, indexWords, parentWords;
        uint64_t placeKey;   // its place (instanceKey) and section: what a primary ray's VG_SEEN word stands for
        uint32_t section;
    };
    // Per recent frame its section entries' places and sections, for the words read back (VgSeen)
    struct VgSeenTable
    {
        uint64_t frame = 0;
        std::vector<std::pair<uint64_t, uint32_t>> entries;
    };
    std::deque<VgSeenTable> vgSeenTables;
    static_assert(MaxVgSections == VgSeenWords);

    Buffer vgData;
    RangeAllocator vgDataRanges, vgVertexRanges, vgIndexRanges;
    std::unordered_map<uint64_t, VgMeshGpu> vgMeshes;   // by ReliefKey
    std::unordered_set<uint64_t> vgAsked;               // relief keys read back for the bake
    std::unordered_map<uint64_t, VgPlace> vgPlaces;     // by instanceKey
    std::deque<VgRetired> vgRetired;
    std::deque<uint64_t> vgUploads;                     // meshes to upload, in turn
    Buffer   vgReadback;
    uint64_t vgReadbackFrame = 0;
    std::vector<VgRequest> vgRequests;
    std::shared_ptr<VgBatch> vgBatch;
    // The worker; at the process's end (ExitProcess has ended it by then) let go of, never joined: that would wait in the
    // loader lock
    struct VgThread
    {
        std::thread thread;
        ~VgThread()
        {
            if (thread.joinable())
                thread.detach();
        }
    } vgWorker;
    std::atomic<bool> vgCancel{ false };
    std::shared_ptr<std::unordered_map<uint64_t, std::shared_ptr<vg::Mesh>>> vgCache;   // the level's file: the worker's
    uint32_t vgBatches = 0;
    uint32_t vgReliefSeen = UINT32_MAX;
    uint64_t vgQuietSince = 0;
    float    vgBias = 1.0f;                             // on the pixels: grows when the triangles do not fit
    bool     vgBiasSet = false;                         // from the level's first estimate
    uint64_t vgBiasFrame = 0;
    bool     vgFullLogged = false;
    bool     vgRoomLogged = false;
    uint64_t vgDicedLogged = 0;
    uint64_t vgPartnersLogged = 0;
    uint64_t vgPartnerSlowLogged = 0;
    uint64_t vgUpdateSlowLogged = 0;
    std::vector<VgDraw> vgDraws;                        // this frame's sections, after the stand-ins
    // The level's preparation (VgPreparing): sections of places in view not built yet, at the last update, and when that was
    uint32_t vgInViewUnbuilt = 0, vgInViewFirst = 0;
    uint64_t vgUpdatedFrame = 0, vgLastFrame = 0;
    // The hold (VirtualGeometryHolding), read by the game's thread
    std::atomic<bool> vgHold{ false };
    std::atomic<uint32_t> vgHoldDone{ 0 }, vgHoldTotal{ 0 };
    std::mutex  vgStatusMutex;
    std::string vgHoldStatus;

    void VgSetStatus(const std::string& status)
    {
        std::lock_guard lock(vgStatusMutex);
        vgHoldStatus = status;
    }

    float MaxScale(const Float4x4& m)
    {
        float s = 0.0f;
        for (int r = 0; r < 3; ++r)
            s = std::max(s, std::sqrt(m.m[r][0] * m.m[r][0] + m.m[r][1] * m.m[r][1] + m.m[r][2] * m.m[r][2]));
        return s;
    }

    Float3 VgToWorld(const float p[3], const Float4x4& m)   // row vectors: world = p * m
    {
        return { p[0] * m.m[0][0] + p[1] * m.m[1][0] + p[2] * m.m[2][0] + m.m[3][0],
                 p[0] * m.m[0][1] + p[1] * m.m[1][1] + p[2] * m.m[2][1] + m.m[3][1],
                 p[0] * m.m[0][2] + p[1] * m.m[1][2] + p[2] * m.m[2][2] + m.m[3][2] };
    }

    float VgDistance(const Float3& a, const Float3& b)
    {
        const float x = a.x - b.x, y = a.y - b.y, z = a.z - b.z;
        return std::sqrt(x * x + y * y + z * z);
    }

    // The log2 of the power of two at least x, 0..VgMaxLog
    uint32_t VgLogCeil(float x)
    {
        uint32_t l = 0;
        while (l < VgMaxLog && static_cast<float>(1u << l) < x)
            ++l;
        return l;
    }

    uint32_t VgLogFloor(float x)
    {
        uint32_t l = 0;
        while (l < 31 && static_cast<float>(2u << l) <= x)
            ++l;
        return l;
    }

    // The worker: the batch's meshes from the level's cache, the rest baked, then the cache written
    void VgWork(std::shared_ptr<VgBatch> batch, std::filesystem::path path, vg::BakeSettings settings, bool hold)
    {
        if (!vgCache)
        {
            vgCache = std::make_shared<std::unordered_map<uint64_t, std::shared_ptr<vg::Mesh>>>();
            if (hold)
                VgSetStatus("Reading the level's cache");
            if (vg::LoadCache(path, *vgCache))
                spdlog::info("PathTracing: virtual geometry cache {} holds {} meshes", path.string(), vgCache->size());
        }
        bool dirty = false;
        uint32_t baked = 0, cached = 0, failed = 0;
        const auto start = std::chrono::steady_clock::now();
        for (size_t i = 0; i < batch->sources.size() && !vgCancel.load(); ++i)
        {
            const vg::Source& source = batch->sources[i];
            const uint64_t hash = vg::SourceHash(source, settings);
            const auto it = vgCache->find(hash);
            if (it != vgCache->end())
            {
                batch->results[i] = it->second;
                ++cached;
            }
            else
            {
                if (hold)
                    VgSetStatus("Baking " + source.name);
                batch->results[i] = vg::Bake(source, settings, hash);
                if (batch->results[i])
                {
                    (*vgCache)[hash] = batch->results[i];
                    dirty = true;
                    ++baked;
                }
                else
                    ++failed;
            }
            if (hold)
                vgHoldDone.store(static_cast<uint32_t>(i + 1));
        }
        if (dirty && !vgCancel.load())
        {
            if (hold)
                VgSetStatus("Writing the level's cache");
            if (!vg::SaveCache(path, *vgCache))
                spdlog::warn("PathTracing: virtual geometry cache {} could not be written", path.string());
        }
        const auto ms = std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now() - start).count();
        uint64_t patches = 0, sections = 0, curtains = 0, base = 0;
        for (const auto& mesh : batch->results)
            if (mesh)
            {
                patches += mesh->patches.size();
                sections += mesh->sections.size();
                base += mesh->baseTriangles;
                for (const auto& p : mesh->patches)
                    for (uint32_t e = 0; e < 3; ++e)
                        curtains += (p.flags & (vg::PatchCurtain << e)) && !(p.flags & vg::PatchFlat) ? 1 : 0;
            }
        spdlog::info("PathTracing: virtual geometry batch of {} meshes: {} from the cache, {} baked, {} failed, {} ms; {} triangles "
            "into {} patches ({} curtain edges) in {} sections", batch->sources.size(), cached, baked, failed, ms, base, patches,
            curtains, sections);
        batch->finished.store(true);
        if (hold)
            vgHold.store(false);
    }

    void VgJoin()
    {
        if (vgWorker.thread.joinable())
            vgWorker.thread.join();
    }

    // The relief meshes built since the last batch, read back from the arenas once no more are built for a while
    void VgAsk(List* list, const Frame& frame)
    {
        vgLastFrame = frame.index;
        if (reliefMeshesBuilt != vgReliefSeen)
        {
            vgReliefSeen = reliefMeshesBuilt;
            vgQuietSince = frame.index;
        }
        if (vgBatch || vgReadback.resource || frame.index < vgQuietSince + VgQuietFrames)
            return;
        struct Found { const Instance* inst = nullptr; float scale = 0.0f; };
        std::unordered_map<uint64_t, Found> found;
        std::vector<uint64_t> order;
        const auto visit = [&](const Instance& inst)
        {
            if (inst.geometry.vertexBase >= StaticVertices || !ReliefFor(inst))
                return;
            const uint64_t key = ReliefKey(inst);
            if (vgAsked.contains(key))
                return;
            Found& f = found[key];
            if (!f.inst)
            {
                f.inst = &inst;
                order.push_back(key);
            }
            f.scale = std::max(f.scale, MaxScale(inst.localToWorld));
        };
        for (const auto& inst : frameInstances)
            visit(inst);
        for (const auto& inst : worldInstances)
            visit(inst);
        if (order.empty())
            return;

        vgRequests.clear();
        uint64_t total = 0;
        const auto take = [&](uint64_t bytes)
        {
            const uint64_t at = total;
            total += (bytes + 15) & ~15ull;
            return at;
        };
        for (const uint64_t key : order)
        {
            const Found& f = found[key];
            const ReliefMesh& m = reliefMeshes[key];
            const Geometry& g = f.inst->geometry;
            const uint64_t bytes = static_cast<uint64_t>(g.vertexCount) * VertexStride + static_cast<uint64_t>(g.indexCount) * 4 +
                ReliefHeaderBytes + static_cast<uint64_t>(m.triangles) * ReliefSeamBytes + 64;
            if (!vgRequests.empty() && total + bytes > MaxVgReadbackBytes)
                break;   // the next batch
            VgRequest r;
            r.key = key;
            r.vertexCount = g.vertexCount;
            r.indexCount = g.indexCount;
            r.packed = f.inst->vertexColour;
            r.vertexAt = take(static_cast<uint64_t>(g.vertexCount) * VertexStride);
            r.indexAt = take(static_cast<uint64_t>(g.indexCount) * 4);
            r.headerAt = take(ReliefHeaderBytes);
            r.seamAt = take(static_cast<uint64_t>(m.triangles) * ReliefSeamBytes);
            const ReliefMaps maps = ReliefMapsOf(*f.inst);
            vg::Source& s = r.source;
            s.rowU[0] = maps.rowU.x; s.rowU[1] = maps.rowU.y; s.rowU[2] = maps.rowU.z; s.rowU[3] = maps.rowU.w;
            s.rowV[0] = maps.rowV.x; s.rowV[1] = maps.rowV.y; s.rowV[2] = maps.rowV.z; s.rowV[3] = maps.rowV.w;
            s.mapWidth = m.map.width;
            s.mapHeight = m.map.height;
            s.maxScale = std::max(f.scale, 1e-3f);
            s.name = m.materialName;
            vgRequests.push_back(std::move(r));
        }
        if (!CreateBuffer(vgReadback, total, D3D12_HEAP_TYPE_READBACK, D3D12_RESOURCE_FLAG_NONE, "virtual geometry readback"))
        {
            vgRequests.clear();
            return;
        }
        Transition(list, vertexArena, D3D12_RESOURCE_STATE_COPY_SOURCE);
        Transition(list, indexArena, D3D12_RESOURCE_STATE_COPY_SOURCE);
        for (const VgRequest& r : vgRequests)
        {
            vgAsked.insert(r.key);
            const ReliefMesh& m = reliefMeshes[r.key];
            const Geometry& g = found[r.key].inst->geometry;
            list->CopyBufferRegion(vgReadback.resource, r.vertexAt, vertexArena.resource,
                static_cast<uint64_t>(g.vertexBase) * VertexStride, static_cast<uint64_t>(r.vertexCount) * VertexStride);
            list->CopyBufferRegion(vgReadback.resource, r.indexAt, indexArena.resource, static_cast<uint64_t>(g.indexBase) * 4,
                static_cast<uint64_t>(r.indexCount) * 4);
            list->CopyBufferRegion(vgReadback.resource, r.headerAt, vertexArena.resource, m.Block(), ReliefHeaderBytes);
            list->CopyBufferRegion(vgReadback.resource, r.seamAt, vertexArena.resource,
                m.Block() + ReliefHeaderBytes + static_cast<uint64_t>(m.triangles) * ReliefBoxBytes,
                static_cast<uint64_t>(m.triangles) * ReliefSeamBytes);
        }
        vgReadbackFrame = frame.index;
        spdlog::info("PathTracing: virtual geometry reads back {} relief meshes ({} KB)", vgRequests.size(), total >> 10);
    }

    // As displace.hlsl UnpackNormal
    void VgUnpackNormal(uint32_t p, float* n)
    {
        n[0] = n[1] = n[2] = 0.0f;
        if (p == 0x80008000u)
            return;
        float x = static_cast<float>(static_cast<int16_t>(p & 0xFFFF)) / 32767.0f;
        float y = static_cast<float>(static_cast<int16_t>(p >> 16)) / 32767.0f;
        float z = 1.0f - std::fabs(x) - std::fabs(y);
        if (z < 0.0f)
        {
            const float ox = x, oy = y;
            x = (1.0f - std::fabs(oy)) * (ox >= 0.0f ? 1.0f : -1.0f);
            y = (1.0f - std::fabs(ox)) * (oy >= 0.0f ? 1.0f : -1.0f);
        }
        const float l = std::sqrt(x * x + y * y + z * z);
        if (l > 0.0f)
        {
            n[0] = x / l;
            n[1] = y / l;
            n[2] = z / l;
        }
    }

    // The readback, once the GPU has written it: the sources to the worker
    void VgCollect(const Frame& frame)
    {
        if (!vgReadback.resource || vgBatch || frame.index < vgReadbackFrame + FramesInFlight + 1)
            return;
        void* mapped = nullptr;
        const D3D12_RANGE range{ 0, static_cast<SIZE_T>(vgReadback.size) };
        if (FAILED(vgReadback.resource->Map(0, &range, &mapped)))
        {
            Release(vgReadback);
            vgRequests.clear();
            return;
        }
        const auto* bytes = static_cast<const uint8_t*>(mapped);
        auto batch = std::make_shared<VgBatch>();
        for (VgRequest& r : vgRequests)
        {
            vg::Source& s = r.source;
            s.vertices.resize(static_cast<size_t>(r.vertexCount) * 8);
            for (uint32_t v = 0; v < r.vertexCount; ++v)
            {
                const uint8_t* at = bytes + r.vertexAt + static_cast<uint64_t>(v) * VertexStride;
                float* out = &s.vertices[static_cast<size_t>(v) * 8];
                std::memcpy(out, at, 12);
                if (r.packed)
                {
                    uint32_t word;
                    std::memcpy(&word, at + 12, 4);
                    VgUnpackNormal(word, out + 3);
                }
                else
                    std::memcpy(out + 3, at + 12, 12);
                std::memcpy(out + 6, at + 24, 8);
            }
            s.indices.resize(r.indexCount);
            std::memcpy(s.indices.data(), bytes + r.indexAt, static_cast<size_t>(r.indexCount) * 4);
            float header[4];
            std::memcpy(header, bytes + r.headerAt, sizeof(header));
            s.scale = header[0];
            s.unitsPerTexel = header[1];
            s.floorHeight = header[3];
            s.seams.resize(r.indexCount / 3);
            std::memcpy(s.seams.data(), bytes + r.seamAt, s.seams.size() * 4);
            batch->keys.push_back(r.key);
            batch->sources.push_back(std::move(s));
        }
        const D3D12_RANGE none{ 0, 0 };
        vgReadback.resource->Unmap(0, &none);
        Release(vgReadback);
        vgRequests.clear();
        batch->results.resize(batch->sources.size());

        // The level's first batch holds the game (pt_capture.cpp), the later ones bake while it plays
        const bool hold = vgBatches++ == 0;
        if (hold)
        {
            vgHoldDone.store(0);
            vgHoldTotal.store(static_cast<uint32_t>(batch->sources.size()));
            VgSetStatus("Preparing");
            vgHold.store(true);
        }
        vg::BakeSettings settings;
        settings.smooth = VirtualGeometrySmooth();
        settings.sectionPatches = VirtualGeometrySectionPatches();
        vgBatch = batch;
        vgCancel.store(false);
        VgJoin();
        vgWorker.thread = std::thread(VgWork, batch, vg::CachePath(LevelSettings::Map()), settings, hold);
    }

    bool VgSmooth(const vg::Mesh& mesh);

    // The worker's meshes, into vgData's ranges, uploaded a few MB a frame
    void VgFinish(List* list)
    {
        if (vgBatch && vgBatch->finished.load())
        {
            VgJoin();
            for (size_t i = 0; i < vgBatch->keys.size(); ++i)
            {
                const auto& mesh = vgBatch->results[i];
                if (!mesh || mesh->patches.empty())
                    continue;
                VgMeshGpu g;
                g.mesh = mesh;
                const uint64_t cornerBytes = mesh->corners.size() * sizeof(vg::Corner);
                const uint64_t patchBytes = mesh->patches.size() * sizeof(vg::Patch);
                const uint64_t bytes = cornerBytes + patchBytes + mesh->trims.size() * 4;
                g.units = static_cast<uint32_t>((bytes + VgDataUnit - 1) / VgDataUnit);
                if (!vgDataRanges.Allocate(g.units, g.first))
                {
                    if (!std::exchange(vgFullLogged, true))
                        spdlog::warn("PathTracing: virtual geometry data full ({} MB); further meshes stay flat", VgDataBytes >> 20);
                    continue;
                }
                g.bytes.resize(static_cast<size_t>(bytes));
                std::memcpy(g.bytes.data(), mesh->corners.data(), static_cast<size_t>(cornerBytes));
                std::memcpy(g.bytes.data() + cornerBytes, mesh->patches.data(), static_cast<size_t>(patchBytes));
                if (!mesh->trims.empty())
                    std::memcpy(g.bytes.data() + cornerBytes + patchBytes, mesh->trims.data(), mesh->trims.size() * 4);
                g.patchSection.assign(mesh->patches.size(), 0);
                g.smooth = VgSmooth(*mesh);
                g.sectionLength.assign(mesh->sections.size(), 0.0f);
                g.sectionLength2.assign(mesh->sections.size(), 0.0f);
                g.sectionTexels2.assign(mesh->sections.size(), 0.0f);
                for (uint32_t s = 0; s < mesh->sections.size(); ++s)
                    for (uint32_t p = 0; p < mesh->sections[s].count; ++p)
                    {
                        const vg::PatchInfo& info = mesh->info[mesh->sections[s].first + p];
                        g.patchSection[mesh->sections[s].first + p] = s;
                        g.sectionLength[s] = std::max(g.sectionLength[s], info.length);
                        g.sectionLength2[s] += info.length * info.length;
                        g.sectionTexels2[s] += std::max(info.texels * info.texels, 1.0f);
                    }
                vgMeshes[vgBatch->keys[i]] = std::move(g);
                vgUploads.push_back(vgBatch->keys[i]);
            }
            vgBatch.reset();
        }
        if (vgUploads.empty())
            return;
        Transition(list, vgData, D3D12_RESOURCE_STATE_COPY_DEST);
        uint64_t budget = VgUploadPerFrame;
        while (!vgUploads.empty() && budget > 0)
        {
            VgMeshGpu& g = vgMeshes[vgUploads.front()];
            const uint64_t size = std::min<uint64_t>(g.bytes.size() - g.uploaded, std::min(budget, UploadPageBytes));
            D3D12_GPU_VIRTUAL_ADDRESS va = 0;
            uint8_t* space = UploadSpace(size, va);
            if (!space)
                break;
            std::memcpy(space, g.bytes.data() + g.uploaded, static_cast<size_t>(size));
            ID3D12Resource* page = nullptr;
            uint64_t offset = 0;
            for (const Buffer& p : uploadPages[Slot()])
                if (p.resource && va >= p.Va() && va < p.Va() + p.size)
                {
                    page = p.resource;
                    offset = va - p.Va();
                }
            if (!page)
                break;
            list->CopyBufferRegion(vgData.resource, static_cast<uint64_t>(g.CornerAt()) + g.uploaded, page, offset, size);
            g.uploaded += size;
            budget -= size;
            if (g.uploaded == g.bytes.size())
            {
                g.ready = true;
                g.bytes = {};
                vgUploads.pop_front();
            }
        }
        Transition(list, vgData, D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
    }

    void VgRetire(VgSection& s, uint64_t frame)
    {
        if (s.vertexUnits || s.indexUnits || s.blasRange.count)
            vgRetired.push_back({ frame, s.vertexFirst, s.vertexUnits, s.indexFirst, s.indexUnits, s.blasRange });
        s = {};
    }

    void VgRetirePlace(VgPlace& place, uint64_t frame)
    {
        for (auto& s : place.sections)
            VgRetire(s, frame);
        place.built = 0;
    }

    // A complete place of the instance, its sections traced in its stead (WriteInstance); none when they do not fit
    const VgPlace* VgPlaceFor(const Instance& inst)
    {
        const auto it = vgPlaces.find(inst.instanceKey);
        if (it == vgPlaces.end() || !it->second.Complete() || it->second.meshKey != ReliefKey(inst) ||
            vgDraws.size() + it->second.sections.size() > MaxVgSections)
            return nullptr;
        return &it->second;
    }

    // The mesh and where it stands: the game's other draws and remembered copies of one placed mesh share it (VgSpots)
    uint64_t VgSpotKey(const Instance& inst)
    {
        uint64_t h = 1469598103934665603ull;
        const auto mix = [&](uint64_t v) { h = (h ^ v) * 1099511628211ull; };
        mix(inst.geometry.vertexBase);
        mix(inst.geometry.indexBase);
        mix(inst.geometry.indexCount);
        for (int r = 0; r < 4; ++r)
            for (int c = 0; c < 3; ++c)
                mix(static_cast<uint64_t>(std::llround(inst.localToWorld.m[r][c] * (r == 3 ? 8.0f : 1024.0f))));
        return h;
    }

    // The relief's depth, object units
    float VgDepth(const vg::Mesh& mesh)
    {
        return std::fabs(mesh.floorHeight * mesh.scale);
    }

    bool VgSmooth(const vg::Mesh& mesh)
    {
        for (const auto& p : mesh.patches)
            if (p.flags & (vg::PatchSmoothEdge * 7))
                return true;
        return false;
    }

    // ---- Partners: where another relief meets a seam (vg.hlsl Partner). Each place's open edges go into a world grid;
    // a curtained edge of it takes as partner any open edge of a relief on the same line (another mesh's, or another
    // face of its own mesh across a hard edge) whose face turns from it by up to VgPartnerAngle, over the stretch the
    // two share
    constexpr float    VgGridCell       = 32.0f;     // world units
    constexpr float    VgPartnerCos     = -0.1737f;  // cos 100 degrees: the faces turn by at most this much
    constexpr uint32_t VgPartnerWords   = 20;        // vg.hlsl PARTNER_BYTES / 4
    constexpr uint32_t VgPartnersAnEdge = 2;
    constexpr uint32_t VgMaxPartners    = 8;         // a parent's, vg.hlsl MAX_PARTNERS
    constexpr uint32_t VgPartnerStrip   = 1;         // vg.hlsl PARTNER_STRIP: a curtain here becomes a joining strip
    constexpr uint32_t VgPartnerCorner  = 2;         // vg.hlsl PARTNER_CORNER: an outside corner, trimmed (PartnerTrim)

    Float3 VgSub(const Float3& a, const Float3& b) { return { a.x - b.x, a.y - b.y, a.z - b.z }; }
    Float3 VgAdd(const Float3& a, const Float3& b) { return { a.x + b.x, a.y + b.y, a.z + b.z }; }
    Float3 VgMul(const Float3& a, float s) { return { a.x * s, a.y * s, a.z * s }; }
    float  VgDot(const Float3& a, const Float3& b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
    Float3 VgCross(const Float3& a, const Float3& b) { return { a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x }; }
    Float3 VgLerp(const Float3& a, const Float3& b, float t) { return VgAdd(a, VgMul(VgSub(b, a), t)); }
    Float3 VgUnit(const Float3& a)
    {
        const float l = std::sqrt(VgDot(a, a));
        return l > 1e-12f ? VgMul(a, 1.0f / l) : Float3{ 0.0f, 0.0f, 0.0f };
    }
    // The distance from p to the segment a b, and to the triangle a b c (Ericson, Real-Time Collision Detection 5.1.5)
    float VgSegmentDistance(const Float3& p, const Float3& a, const Float3& b)
    {
        const Float3 ab = VgSub(b, a);
        const float len2 = VgDot(ab, ab);
        const float t = len2 > 0.0f ? std::clamp(VgDot(VgSub(p, a), ab) / len2, 0.0f, 1.0f) : 0.0f;
        return VgDistance(p, VgAdd(a, VgMul(ab, t)));
    }

    float VgTriangleDistance(const Float3& p, const Float3& a, const Float3& b, const Float3& c)
    {
        const Float3 ab = VgSub(b, a), ac = VgSub(c, a), ap = VgSub(p, a);
        const float d1 = VgDot(ab, ap), d2 = VgDot(ac, ap);
        if (d1 <= 0.0f && d2 <= 0.0f)
            return VgDistance(p, a);
        const Float3 bp = VgSub(p, b);
        const float d3 = VgDot(ab, bp), d4 = VgDot(ac, bp);
        if (d3 >= 0.0f && d4 <= d3)
            return VgDistance(p, b);
        const float vc = d1 * d4 - d3 * d2;
        if (vc <= 0.0f && d1 >= 0.0f && d3 <= 0.0f)
            return VgDistance(p, VgAdd(a, VgMul(ab, d1 / (d1 - d3))));
        const Float3 cp = VgSub(p, c);
        const float d5 = VgDot(ab, cp), d6 = VgDot(ac, cp);
        if (d6 >= 0.0f && d5 <= d6)
            return VgDistance(p, c);
        const float vb = d5 * d2 - d1 * d6;
        if (vb <= 0.0f && d2 >= 0.0f && d6 <= 0.0f)
            return VgDistance(p, VgAdd(a, VgMul(ac, d2 / (d2 - d6))));
        const float va = d3 * d6 - d5 * d4;
        if (va <= 0.0f && (d4 - d3) >= 0.0f && (d5 - d6) >= 0.0f)
            return VgDistance(p, VgAdd(b, VgMul(VgSub(c, b), (d4 - d3) / ((d4 - d3) + (d5 - d6)))));
        const float denom = va + vb + vc;
        if (std::fabs(denom) < 1e-20f)
            return std::min({ VgDistance(p, a), VgDistance(p, b), VgDistance(p, c) });
        const float v = vb / denom, w = vc / denom;
        return VgDistance(p, VgAdd(a, VgAdd(VgMul(ab, v), VgMul(ac, w))));
    }

    Float3 VgVector(const float v[3], const Float4x4& m)   // a direction: the linear part only
    {
        return { v[0] * m.m[0][0] + v[1] * m.m[1][0] + v[2] * m.m[2][0],
                 v[0] * m.m[0][1] + v[1] * m.m[1][1] + v[2] * m.m[2][1],
                 v[0] * m.m[0][2] + v[1] * m.m[1][2] + v[2] * m.m[2][2] };
    }

    uint64_t VgCellKey(const Float3& p)
    {
        const auto q = [](float v) { return static_cast<uint64_t>(static_cast<int64_t>(std::floor(v / VgGridCell)) + (1 << 20)) & 0x1FFFFFull; };
        return q(p.x) | (q(p.y) << 21) | (q(p.z) << 42);
    }

    // The grid's cells along a world edge (its points every half cell)
    void VgEdgeCells(const Float3& a, const Float3& b, std::vector<uint64_t>& out)
    {
        const float length = std::sqrt(VgDot(VgSub(b, a), VgSub(b, a)));
        const uint32_t steps = std::min<uint32_t>(static_cast<uint32_t>(length / (0.5f * VgGridCell)) + 1, 4096);
        for (uint32_t i = 0; i <= steps; ++i)
        {
            const uint64_t key = VgCellKey(VgLerp(a, b, static_cast<float>(i) / static_cast<float>(steps)));
            if (std::find(out.begin(), out.end(), key) == out.end())
                out.push_back(key);
        }
    }

    // The mesh's open edges: of its parents' edges, those no other relief parent has by its two corners
    void VgOpenEdges(VgMeshGpu& gpu)
    {
        if (gpu.openEdgesBuilt)
            return;
        gpu.openEdgesBuilt = true;
        const vg::Mesh& mesh = *gpu.mesh;
        struct Parent { uint32_t corners[3]; uint8_t curtain = 0, bridge = 0; bool flat = false; };
        std::unordered_map<uint32_t, Parent> parents;
        for (const vg::Patch& p : mesh.patches)
        {
            Parent& parent = parents[p.parent];
            std::memcpy(parent.corners, p.corners, sizeof(parent.corners));
            parent.flat |= (p.flags & vg::PatchFlat) != 0;
            for (uint32_t e = 0; e < 3; ++e)
            {
                const uint32_t k = (p.flags >> (vg::PatchBaseEdgeShift + 2 * e)) & 3u;
                if (k >= 3)
                    continue;
                if (p.flags & (vg::PatchCurtain << e))
                    parent.curtain |= static_cast<uint8_t>(1u << k);
                if (p.flags & (vg::PatchBridge << e))
                    parent.bridge |= static_cast<uint8_t>(1u << k);
            }
        }
        const auto pairKey = [](uint32_t a, uint32_t b) { return (static_cast<uint64_t>(std::min(a, b)) << 32) | std::max(a, b); };
        std::unordered_map<uint64_t, uint32_t> uses;
        for (const auto& [t, parent] : parents)
            if (!parent.flat)
                for (uint32_t k = 0; k < 3; ++k)
                    ++uses[pairKey(parent.corners[k], parent.corners[(k + 1) % 3])];
        for (const auto& [t, parent] : parents)
            if (!parent.flat)
                for (uint32_t k = 0; k < 3; ++k)
                {
                    auto& list = gpu.cornerParents[parent.corners[k]];
                    if (std::find(list.begin(), list.end(), t) == list.end())
                        list.push_back(t);
                }
        for (const auto& [t, parent] : parents)
        {
            if (parent.flat)
                continue;
            for (uint32_t k = 0; k < 3; ++k)
            {
                const uint32_t a = parent.corners[k], b = parent.corners[(k + 1) % 3];
                if (a == b || uses[pairKey(a, b)] != 1)
                    continue;
                const bool curtain = (parent.curtain & (1u << k)) && !(parent.bridge & (1u << k));
                gpu.openEdges.push_back({ t, std::min(a, b), std::max(a, b), parent.corners[(k + 2) % 3], static_cast<uint8_t>(k), curtain });
            }
        }
    }

    void VgDirtyBeside(uint64_t placeKey, const VgPlace& place);

    // The place's open edges into the grid; the places beside them look for partners again
    void VgIndexPlace(uint64_t placeKey, VgPlace& place, const Instance& inst, VgMeshGpu& gpu)
    {
        VgOpenEdges(gpu);
        place.indexed = true;
        place.partnersDirty = true;
        place.toWorld = inst.localToWorld;
        if (!InverseAffine(inst.localToWorld, place.toObject))
            place.toObject = inst.localToWorld;
        place.worldEdges.clear();
        place.gridCells.clear();
        const ReliefMesh* relief = ReliefFor(inst);
        if (!relief)
            return;
        const vg::Mesh& mesh = *gpu.mesh;
        const Float4x4& m = inst.localToWorld;
        const float w = static_cast<float>(relief->map.width), h = static_cast<float>(relief->map.height);
        std::unordered_set<uint64_t> cellSet;
        std::vector<uint64_t> cells;
        for (const VgMeshGpu::OpenEdge& oe : gpu.openEdges)
        {
            const vg::Corner& ca = mesh.corners[oe.lo];
            const vg::Corner& cb = mesh.corners[oe.hi];
            const vg::Corner& cc = mesh.corners[oe.third];
            VgPlace::WorldEdge we{};
            we.a = VgToWorld(ca.position, m);
            we.b = VgToWorld(cb.position, m);
            const Float3 c = VgToWorld(cc.position, m);
            const float na[3]{ ca.normal[0] * mesh.scale, ca.normal[1] * mesh.scale, ca.normal[2] * mesh.scale };
            const float nb[3]{ cb.normal[0] * mesh.scale, cb.normal[1] * mesh.scale, cb.normal[2] * mesh.scale };
            we.da = VgVector(na, m);
            we.db = VgVector(nb, m);
            std::memcpy(we.ua, ca.uv, 8);
            std::memcpy(we.ub, cb.uv, 8);
            const Float3 edge = VgSub(we.b, we.a);
            const float length = std::sqrt(VgDot(edge, edge));
            if (!(length > 1e-4f))
                continue;
            Float3 facing = VgUnit(VgCross(edge, VgSub(c, we.a)));
            const Float3 normals = VgAdd(VgAdd(VgVector(ca.normal, m), VgVector(cb.normal, m)), VgVector(cc.normal, m));
            if (VgDot(facing, normals) < 0.0f)
                facing = VgMul(facing, -1.0f);
            we.facing = facing;
            const Float3 u = VgMul(edge, 1.0f / length);
            const Float3 off = VgSub(c, we.a);
            we.inward = VgUnit(VgSub(off, VgMul(u, VgDot(off, u))));
            const float du = (cb.uv[0] - ca.uv[0]) * w, dv = (cb.uv[1] - ca.uv[1]) * h;
            we.texelsPerUnit = std::sqrt(du * du + dv * dv) / length;
            we.slot = relief->map.slot;
            we.floorHeight = mesh.floorHeight;
            we.lo = oe.lo;
            we.hi = oe.hi;
            we.parent = oe.parent;
            we.k = oe.k;
            we.curtain = oe.curtain;
            const uint32_t index = static_cast<uint32_t>(place.worldEdges.size());
            place.worldEdges.push_back(we);
            cells.clear();
            VgEdgeCells(we.a, we.b, cells);
            for (const uint64_t cell : cells)
            {
                vgEdgeGrid[cell].push_back({ placeKey, index });
                if (cellSet.insert(cell).second)
                    place.gridCells.push_back(cell);
            }
        }
        VgDirtyBeside(placeKey, place);
    }

    // The places with edges in the place's cells look for partners again
    void VgDirtyBeside(uint64_t placeKey, const VgPlace& place)
    {
        std::unordered_set<uint64_t> others;
        for (const uint64_t cell : place.gridCells)
            if (const auto it = vgEdgeGrid.find(cell); it != vgEdgeGrid.end())
                for (const auto& ref : it->second)
                    if (ref.first != placeKey)
                        others.insert(ref.first);
        for (const uint64_t key : others)
            if (const auto it = vgPlaces.find(key); it != vgPlaces.end())
                it->second.partnersDirty = true;
    }

    void VgUnindexPlace(uint64_t placeKey, VgPlace& place)
    {
        VgDirtyBeside(placeKey, place);
        for (const uint64_t cell : place.gridCells)
        {
            const auto it = vgEdgeGrid.find(cell);
            if (it == vgEdgeGrid.end())
                continue;
            auto& list = it->second;
            list.erase(std::remove_if(list.begin(), list.end(), [&](const auto& e) { return e.first == placeKey; }), list.end());
            if (list.empty())
                vgEdgeGrid.erase(it);
        }
        place.gridCells.clear();
        place.worldEdges.clear();
        place.indexed = false;
    }

    // The place's partner records again; partnerGen moves when they changed (its sections are built again). A record
    // (vg.hlsl Partner, PartnerTrim) is a stretch of one of its edges another relief meets: a joining strip where the edge
    // hangs a curtain, and where it is an outside corner with another place a corner the two trim each other on (as
    // Trim's lines do inside a mesh), given to every parent on the edge's ends too
    void VgPartners(uint64_t placeKey, VgPlace& place)
    {
        place.partnersDirty = false;
        using Words = std::array<uint32_t, VgPartnerWords>;
        std::map<uint32_t, std::vector<Words>> own, beside;   // per parent: its edges' records, its neighbours' corners
        const auto meshIt = vgMeshes.find(place.indexKey);
        const VgMeshGpu* gpu = meshIt != vgMeshes.end() ? &meshIt->second : nullptr;
        std::vector<uint64_t> cells;
        for (const VgPlace::WorldEdge& edgeOwn : place.worldEdges)
        {
            const Float3 edge = VgSub(edgeOwn.b, edgeOwn.a);
            const float length = std::sqrt(VgDot(edge, edge));
            const Float3 u = VgMul(edge, 1.0f / length);
            const float tolerance = std::max(0.1f, 2e-4f * length);
            struct Found { float lo, hi; const VgPlace::WorldEdge* other; bool strip, corner; };
            std::vector<Found> found;
            cells.clear();
            VgEdgeCells(edgeOwn.a, edgeOwn.b, cells);
            const uint32_t stamp = ++vgPartnerStamp;
            for (const uint64_t cell : cells)
            {
                const auto it = vgEdgeGrid.find(cell);
                if (it == vgEdgeGrid.end())
                    continue;
                for (const auto& ref : it->second)
                {
                    const VgPlace* otherPlace = ref.first == placeKey ? &place : nullptr;
                    if (!otherPlace)
                    {
                        const auto pi = vgPlaces.find(ref.first);
                        if (pi == vgPlaces.end())
                            continue;
                        otherPlace = &pi->second;
                    }
                    if (ref.second >= otherPlace->worldEdges.size())
                        continue;
                    const VgPlace::WorldEdge& other = otherPlace->worldEdges[ref.second];
                    if (other.stamp == stamp)
                        continue;
                    other.stamp = stamp;
                    if (ref.first == placeKey && other.parent == edgeOwn.parent)
                        continue;
                    // On the same line
                    const auto along = [&](const Float3& p, float& t)
                    {
                        const Float3 d = VgSub(p, edgeOwn.a);
                        t = VgDot(d, u);
                        const Float3 off = VgSub(d, VgMul(u, t));
                        return VgDot(off, off) <= tolerance * tolerance;
                    };
                    float ta, tb;
                    if (!along(other.a, ta) || !along(other.b, tb))
                        continue;
                    const float lo = std::max(0.0f, std::min(ta, tb) / length), hi = std::min(1.0f, std::max(ta, tb) / length);
                    if ((hi - lo) * length < 2.0f * tolerance)
                        continue;
                    // A face beside it, turning by up to the angle (not one lying over it)
                    if (VgDot(edgeOwn.facing, other.facing) < VgPartnerCos || VgDot(edgeOwn.inward, other.inward) > 0.5f)
                        continue;
                    // An outside corner (displace.hlsl CornerKind) with another place: inside a mesh Trim's lines have it
                    const bool angled = VgDot(edgeOwn.facing, other.facing) < 0.999f;
                    const bool corner = angled && ref.first != placeKey && !(VgDot(other.facing, edgeOwn.inward) > 1e-3f);
                    if (!edgeOwn.curtain && !corner)
                        continue;
                    found.push_back({ lo, hi, &other, edgeOwn.curtain, corner });
                }
            }
            // The longest shares first, each over a stretch the others do not hold
            std::sort(found.begin(), found.end(), [](const Found& x, const Found& y) { return x.hi - x.lo > y.hi - y.lo; });
            std::vector<Found> kept;
            for (const Found& f : found)
            {
                if (kept.size() >= VgPartnersAnEdge)
                    break;
                bool overlaps = false;
                for (const Found& k : kept)
                    overlaps |= std::min(f.hi, k.hi) - std::max(f.lo, k.lo) > 0.5f * (f.hi - f.lo);
                if (!overlaps)
                    kept.push_back(f);
            }
            for (const Found& f : kept)
            {
                const VgPlace::WorldEdge& other = *f.other;
                const Float3 oe = VgSub(other.b, other.a);
                const float oLen2 = std::max(VgDot(oe, oe), 1e-12f);
                Words w{};
                const float taus[2]{ f.lo, f.hi };
                std::memcpy(&w[0], &taus[0], 4);
                std::memcpy(&w[1], &taus[1], 4);
                w[2] = edgeOwn.k;
                w[3] = other.slot;
                const float bias = edgeOwn.texelsPerUnit > 1e-9f && other.texelsPerUnit > 1e-9f ? std::log2(other.texelsPerUnit / edgeOwn.texelsPerUnit) : 0.0f;
                std::memcpy(&w[7], &bias, 4);
                std::memcpy(&w[11], &other.floorHeight, 4);
                for (int i = 0; i < 2; ++i)
                {
                    const Float3 p = VgLerp(edgeOwn.a, edgeOwn.b, taus[i]);
                    const float s = std::clamp(VgDot(VgSub(p, other.a), oe) / oLen2, 0.0f, 1.0f);
                    const Float3 dw = VgLerp(other.da, other.db, s);
                    const float dv[3]{ dw.x, dw.y, dw.z };
                    const Float3 d = VgVector(dv, place.toObject);
                    const float uv[2]{ other.ua[0] + (other.ub[0] - other.ua[0]) * s, other.ua[1] + (other.ub[1] - other.ua[1]) * s };
                    std::memcpy(&w[i == 0 ? 4u : 8u], &d, 12);
                    std::memcpy(&w[12 + 2 * i], uv, 8);
                }
                w[16] = edgeOwn.lo;
                w[17] = edgeOwn.hi;
                w[18] = (f.strip ? VgPartnerStrip : 0u) | (f.corner ? VgPartnerCorner : 0u);
                own[edgeOwn.parent].push_back(w);
                // The corner to the parents on its ends (their points near it are taken back alike), not as a strip
                if (f.corner && gpu)
                {
                    Words n = w;
                    n[2] = 3;
                    n[18] = VgPartnerCorner;
                    for (const uint32_t end : { edgeOwn.lo, edgeOwn.hi })
                        if (const auto cp = gpu->cornerParents.find(end); cp != gpu->cornerParents.end())
                            for (const uint32_t t : cp->second)
                                if (t != edgeOwn.parent)
                                {
                                    auto& list = beside[t];
                                    if (std::find(list.begin(), list.end(), n) == list.end())
                                        list.push_back(n);
                                }
                }
            }
        }
        // Per parent its own edges' records first, then its neighbours' corners, at most VgMaxPartners
        for (auto& [t, list] : beside)
        {
            auto& mine = own[t];
            for (const Words& w : list)
                if (mine.size() < VgMaxPartners)
                    mine.push_back(w);
        }
        uint64_t hash = 1469598103934665603ull;
        place.partnerWords.clear();
        place.partnerOf.clear();
        for (auto& [t, list] : own)
        {
            if (list.size() > VgMaxPartners)
                list.resize(VgMaxPartners);
            const uint32_t first = static_cast<uint32_t>(place.partnerWords.size() / VgPartnerWords);
            place.partnerOf[t] = { first, static_cast<uint32_t>(list.size()) };
            hash = (hash ^ t) * 1099511628211ull;
            for (const Words& w : list)
            {
                place.partnerWords.insert(place.partnerWords.end(), w.begin(), w.end());
                for (const uint32_t word : w)
                    hash = (hash ^ word) * 1099511628211ull;
            }
        }
        if (hash != place.partnerHash)
        {
            place.partnerHash = hash;
            ++place.partnerGen;
        }
    }

    // The segments (log2) a side or an edge `length` long (world units) over `texels` of the map is diced into, its pixels
    // `pixel` world units wide (with the bias), a triangle `px` pixels: the mips give the heights filtered to that size.
    // A relief under half a pixel deep shows none (flat patches). A curved (PN)
    // span bows out about an eighth of its length: segments enough for that to be off by less than the triangle size.
    // At most a triangle ReliefSmooth texels across, however near: the maps hold no grain finer than that.
    uint32_t VgSegments(float texels, float length, float depth, float pixel, float px, bool curved)
    {
        pixel = std::max(pixel, 1e-6f);
        // Not wider where the relief is shallow on the screen: a relief a pixel or two deep still shows each stone in its
        // shadows and outline, as the box relief traces it texel by texel
        float n = depth < 0.5f * pixel ? 1.0f : length / (px * pixel);
        uint32_t cap = VgLogCeil(texels / std::max(ReliefSmooth(), 1.0f));
        if (curved)
        {
            const float bow = std::sqrt(0.125f * length / (px * pixel));
            n = std::max(n, bow);
            cap = std::max(cap, VgLogCeil(bow));
        }
        return std::min(VgLogCeil(n), cap);
    }

    // A static mesh with relief that moves (a swinging lamp, a turning part) is a new instance each frame: its key holds its
    // transform. Its place follows it, its sections kept (they are in its object space), instead of a new place each frame
    // whose seams the places left behind search every frame (they last VgPlaces' 300 frames: the update's time grew a frame
    // at a time). The rule of the scene's moved copies (seenRigid): the same mesh, listed the frame before and not now,
    // within 260 units of it.
    void VgFollowMoved(uint64_t frameIndex)
    {
        std::unordered_set<uint64_t> listedNow;
        for (const Instance* inst : submittedInstances)
            listedNow.insert(inst->instanceKey);
        uint32_t followed = 0;
        for (const Instance* inst : submittedInstances)
        {
            if (inst->geometry.vertexBase >= StaticVertices || !ReliefFor(*inst) || vgPlaces.contains(inst->instanceKey))
                continue;
            const uint64_t meshKey = ReliefKey(*inst);
            const Float3 at{ inst->localToWorld.m[3][0], inst->localToWorld.m[3][1], inst->localToWorld.m[3][2] };
            uint64_t best = 0;
            float bestD2 = 260.0f * 260.0f;
            for (const auto& [key, place] : vgPlaces)
            {
                if (place.meshKey != meshKey || place.lastFrame >= frameIndex || place.lastFrame + 2 < frameIndex ||
                    listedNow.contains(key))
                    continue;
                const Float3 was{ place.toWorld.m[3][0], place.toWorld.m[3][1], place.toWorld.m[3][2] };
                const Float3 d = VgSub(at, was);
                const float d2 = VgDot(d, d);
                if (d2 < bestD2)
                {
                    bestD2 = d2;
                    best = key;
                }
            }
            if (best == 0)
                continue;
            auto node = vgPlaces.extract(best);
            VgPlace& place = node.mapped();
            if (place.indexed)
                VgUnindexPlace(best, place);
            if (!place.partnerWords.empty())
            {
                place.partnerWords.clear();
                place.partnerOf.clear();
                place.partnerHash = 0;
                ++place.partnerGen;
            }
            place.moving = true;
            place.movedFrame = frameIndex;
            place.toWorld = inst->localToWorld;
            node.key() = inst->instanceKey;
            vgPlaces.insert(std::move(node));
            vgMovedTo[best] = { inst->instanceKey, frameIndex };
            ++followed;
        }
        std::erase_if(vgMovedTo, [&](const auto& e) { return e.second.second + FramesInFlight + 4 < frameIndex; });
        if (followed > 0 && frameIndex >= vgMovedLogged + 300)
        {
            vgMovedLogged = frameIndex;
            spdlog::info("PathTracing: virtual geometry follows {} moving relief mesh(es) this frame", followed);
        }
    }

    // The frame's level of detail: the sections whose detail is off by more than an octave diced again, nearest first
    void VgUpdate(List* list, const Frame& frame)
    {
        while (!vgRetired.empty() && frame.index >= vgRetired.front().frame + FramesInFlight + 1)
        {
            const VgRetired& r = vgRetired.front();
            vgVertexRanges.Free(r.vertexFirst, r.vertexUnits);
            vgIndexRanges.Free(r.indexFirst, r.indexUnits);
            FreeReliefBlas(r.blas);
            vgRetired.pop_front();
        }

        const Float3 cam = frame.camera.position;
        const float proj = std::max(std::fabs(frame.camera.viewToClip.m[1][1]), 1e-3f);
        const float spread = 2.0f / (proj * static_cast<float>(std::max(frame.camera.height, 1u)));
        const float px = VirtualGeometryPixels();
        double estimate = 0.0;   // the near places' triangles at px, about (the bias for the next frames)
        uint64_t floorPatches = 0, inView = 0;
        uint64_t builtSeen = 0, builtSeenOut = 0, builtHidden = 0, builtOut = 0;   // the triangles built, by viewFactor (the overlay)
        uint32_t stale = 0;      // sections built at another bias, still to be built again
        // Out of the view (a cone 1.5 times as wide, for turning), what only the bounces, reflections and shadows see:
        // triangles eight times as wide (three octaves: built again as it comes into view)
        const Float4x4& view = frame.camera.worldToView;
        const float tx = 1.5f / std::max(std::fabs(frame.camera.viewToClip.m[0][0]), 1e-3f);
        const float ty = 1.5f / proj;
        const float kx = std::sqrt(1.0f + tx * tx), ky = std::sqrt(1.0f + ty * ty);
        const bool viewValid = frame.camera.valid;
        const auto outFactor = [&](const Float3& p, float r)
        {
            if (!viewValid)
                return 1.0f;
            const float vx = p.x * view.m[0][0] + p.y * view.m[1][0] + p.z * view.m[2][0] + view.m[3][0];
            const float vy = p.x * view.m[0][1] + p.y * view.m[1][1] + p.z * view.m[2][1] + view.m[3][1];
            const float vz = p.x * view.m[0][2] + p.y * view.m[1][2] + p.z * view.m[2][2] + view.m[3][2];
            const bool in = vz > -r && std::fabs(vx) - r * kx <= vz * tx && std::fabs(vy) - r * ky <= vz * ty;
            return in ? 1.0f : 8.0f;
        };
        // What the camera saw of late (VgSeen, the primary rays' sections half a second back) at full detail where it is
        // in the cone, VgOutPatch as wide out of it (per patch and edge: p, r theirs); in the cone but not seen (behind
        // walls, round corners) four times as wide; out of it eight times
        const auto seenOf = [&](const VgPlace& place, uint32_t s)
        {
            return s < place.seen.size() && place.seen[s] != 0 && place.seen[s] + VgSeenFrames >= frame.index;
        };
        const auto viewFactor = [&](const VgPlace& place, uint32_t s, const Float3& p, float r)
        {
            if (!viewValid)
                return 1.0f;
            if (seenOf(place, s))
                return outFactor(p, r) == 1.0f || !VirtualGeometryOutOfViewCoarse() ? 1.0f : VgOutPatch;
            return outFactor(p, r) == 1.0f ? 4.0f : 8.0f;
        };
        // A seen section's patches out of the cone now (bit k), for VgOutPatch's rebuilds
        const auto coarseNow = [&](const vg::Mesh& mesh, const vg::Section& section, const Float4x4& toWorld, float scale)
        {
            uint64_t mask = 0;
            if (!VirtualGeometryOutOfViewCoarse())
                return mask;   // off: every patch at full detail, none to rebuild for
            for (uint32_t k = 0; k < section.count && k < 64; ++k)
            {
                const vg::PatchInfo& info = mesh.info[section.first + k];
                if (outFactor(VgToWorld(info.center, toWorld), info.radius * scale) != 1.0f)
                    mask |= 1ull << k;
            }
            return mask;
        };
        // A pixel's width (world units) at distance d, with the bias; its log2 is a section's level
        const auto pixelAt = [&](float d) { return std::max(d, 1.0f) * spread * vgBias; };
        const auto levelAt = [&](float d) { return std::log2(pixelAt(d)); };

        // The places' open edges into the grid first, then the partners of the places something came or went beside: the
        // sections below are built with all of this frame's places known
        const auto partnerStart = std::chrono::steady_clock::now();
        uint32_t indexedNow = 0, unindexedNow = 0, searchedNow = 0;
        VgFollowMoved(frame.index);
        for (const Instance* inst : submittedInstances)
        {
            if (inst->geometry.vertexBase >= StaticVertices || !ReliefFor(*inst))
                continue;
            const uint64_t key = ReliefKey(*inst);
            const auto mi = vgMeshes.find(key);
            if (mi == vgMeshes.end() || !mi->second.ready)
                continue;
            VgPlace& place = vgPlaces[inst->instanceKey];
            if (place.moving)
            {
                if (frame.index < place.movedFrame + VgStillFrames)
                    continue;
                place.moving = false;   // still again: its seams join those beside it
            }
            if (place.indexed && place.indexKey != key)
            {
                VgUnindexPlace(inst->instanceKey, place);
                ++unindexedNow;
            }
            if (!place.indexed)
            {
                place.indexKey = key;
                VgIndexPlace(inst->instanceKey, place, *inst, mi->second);
                ++indexedNow;
            }
        }
        bool partnersChanged = false;
        for (auto& [placeKey, place] : vgPlaces)
            if (place.indexed && place.partnersDirty)
            {
                VgPartners(placeKey, place);
                partnersChanged = true;
                ++searchedNow;
            }
        const double partnerMs = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - partnerStart).count();
        if (partnerMs > 2.0 && frame.index >= vgPartnerSlowLogged + 60)
        {
            vgPartnerSlowLogged = frame.index;
            spdlog::info("PathTracing: virtual geometry partners took {:.1f} ms: {} places indexed, {} taken out, {} searched, "
                "{} grid cells", partnerMs, indexedNow, unindexedNow, searchedNow, vgEdgeGrid.size());
        }
        if (partnersChanged && frame.index >= vgPartnersLogged + 120)
        {
            vgPartnersLogged = frame.index;
            size_t records = 0, curtained = 0, places = 0;
            for (const auto& [placeKey, place] : vgPlaces)
            {
                records += place.partnerWords.size() / VgPartnerWords;
                places += place.partnerWords.empty() ? 0 : 1;
                for (const auto& we : place.worldEdges)
                    curtained += we.curtain ? 1 : 0;
            }
            spdlog::info("PathTracing: virtual geometry joins {} stretches of {} curtained seams to the relief beside them "
                "({} of {} places)", records, curtained, places, vgPlaces.size());
        }

        struct Candidate { VgPlace* place; const Instance* inst; const VgMeshGpu* mesh; uint32_t section; bool built; float distance; float level; };
        std::vector<Candidate> candidates;
        for (const Instance* inst : submittedInstances)
        {
            if (inst->geometry.vertexBase >= StaticVertices || !ReliefFor(*inst))
                continue;
            const uint64_t key = ReliefKey(*inst);
            const auto mi = vgMeshes.find(key);
            if (mi == vgMeshes.end() || !mi->second.ready)
                continue;
            const VgMeshGpu& mesh = mi->second;
            VgPlace& place = vgPlaces[inst->instanceKey];
            if (place.meshKey != key)
            {
                VgRetirePlace(place, frame.index);
                place.meshKey = key;
                place.sections.assign(mesh.mesh->sections.size(), VgSection{});
                place.edgeLog.assign(mesh.mesh->edges.size(), 0xFF);
                place.rebuilding.assign(mesh.mesh->sections.size(), 0);
                place.seen.assign(mesh.mesh->sections.size(), 0);
                place.built = 0;
            }
            if (place.lastFrame == frame.index)
                continue;   // listed twice
            place.lastFrame = frame.index;
            const float scale = MaxScale(inst->localToWorld);
            // Far off, where its relief is less than half a pixel deep (and its bulges less than a triangle), a place is
            // traced flat; it takes virtual geometry from there and leaves it an octave further (without the bias: its
            // steps do not switch places)
            const float depth = VgDepth(*mesh.mesh) * scale;
            float finest = 0.0f;
            for (uint32_t s = 0; s < mesh.mesh->sections.size(); ++s)
            {
                const vg::Section& section = mesh.mesh->sections[s];
                const float d = std::max(VgDistance(VgToWorld(section.center, inst->localToWorld), cam) - section.radius * scale, 1.0f);
                const float pixel = d * spread;
                finest = std::max({ finest, depth / (0.5f * pixel), mesh.smooth ? 0.125f * mesh.sectionLength[s] * scale / (px * pixel) : 0.0f });
            }
            const bool active = place.active ? finest > 0.5f : finest > 1.0f;
            if (active != place.active)
            {
                place.active = active;
                if (!active)
                {
                    VgRetirePlace(place, frame.index);
                    std::fill(place.edgeLog.begin(), place.edgeLog.end(), uint8_t(0xFF));
                }
            }
            if (!active)
                continue;
            place.inView = false;
            place.distance = (std::numeric_limits<float>::max)();
            for (uint32_t s = 0; s < mesh.mesh->sections.size(); ++s)
            {
                const vg::Section& section = mesh.mesh->sections[s];
                const Float3 center = VgToWorld(section.center, inst->localToWorld);
                const float d = std::max(VgDistance(center, cam) - section.radius * scale, 1.0f);
                const float factor = viewFactor(place, s, center, section.radius * scale);
                place.inView |= factor < 8.0f;   // in the view's cone (seen, or not yet: not built, behind a wall)
                place.distance = std::min(place.distance, d);
                const float level = levelAt(d * factor);
                // The estimate at its patches' typical distance (its centre's, at least half its radius): its nearest
                // point would count its every patch as finely as the nearest one
                const float typical = std::max({ VgDistance(center, cam), section.radius * scale * 0.5f, 1.0f });
                const float pixel = pixelAt(typical * factor);
                floorPatches += section.count;
                inView += factor == 1.0f ? section.count : 0;
                const bool seen = viewValid && seenOf(place, s);
                (seen ? builtSeen : factor < 8.0f ? builtHidden : builtOut) += place.sections[s].triangles;
                builtSeenOut += seen ? place.sections[s].trianglesCoarse : 0u;
                // Per patch (length / triangle)^2 (VgSegments), at most a triangle ReliefSmooth texels across
                double triangles = static_cast<double>(section.count);
                if (depth >= 0.5f * pixel)
                {
                    const double w = px * pixel;
                    const double feature = std::max(ReliefSmooth(), 1.0f);
                    triangles = std::max(triangles, std::min(mesh.sectionLength2[s] * scale * scale / (w * w),
                        static_cast<double>(mesh.sectionTexels2[s]) / (feature * feature)));
                }
                estimate += triangles;
                const VgSection& state = place.sections[s];
                // A step of the bias moves every level by an octave: not past it, so the sections built at another
                // bias are built again by it (else a step changes nothing, the next one two octaves at once)
                // Seen: built again when a patch built coarse comes into the cone, or enough fine ones left it (VgOutPatch)
                bool turned = false;
                if (state.blas && seen)
                {
                    const uint64_t now = coarseNow(*mesh.mesh, section, inst->localToWorld, scale);
                    turned = (state.coarse & ~now) != 0 || static_cast<uint32_t>(std::popcount(now & ~state.coarse)) >= VgOutPatchesStale;
                }
                if (state.blas && state.bias != vgBias)
                    ++stale;
                else if (state.blas && std::fabs(level - state.level) <= 1.0f && state.partnerGen == place.partnerGen && !turned)
                    continue;
                candidates.push_back({ &place, inst, &mesh, s, state.blas != 0, d, level });
            }
        }
        Timing::SetVirtualGeometry(builtSeen / 1e6f, builtSeenOut / 1e6f, builtHidden / 1e6f, builtOut / 1e6f,
            VirtualGeometryPixels() * vgBias);
        // With timing on, every few seconds: the sections that hold the most triangles, and why (distance, pieces)
        if (Timing::On() && frame.index % 300 == 0)
        {
            struct Heavy { float d, radius, pixel; uint32_t triangles, patches, jobs, finest; bool seen; float texels; };
            std::vector<Heavy> heavy;
            for (auto& [key, place] : vgPlaces)
            {
                const auto mit = vgMeshes.find(place.meshKey);
                if (mit == vgMeshes.end() || !mit->second.mesh || place.lastFrame != frame.index)
                    continue;
                const vg::Mesh& mesh = *mit->second.mesh;
                const Instance* inst = nullptr;
                for (const Instance* i : submittedInstances)
                    if (i->instanceKey == key) { inst = i; break; }
                if (!inst)
                    continue;
                const float scale = MaxScale(inst->localToWorld);
                for (uint32_t s = 0; s < place.sections.size() && s < mesh.sections.size(); ++s)
                {
                    const VgSection& st = place.sections[s];
                    if (!st.blas)
                        continue;
                    const vg::Section& section = mesh.sections[s];
                    const float d = std::max(VgDistance(VgToWorld(section.center, inst->localToWorld), cam) - section.radius * scale, 1.0f);
                    float texels = 0.0f;
                    for (uint32_t p = section.first; p < section.first + section.count; ++p)
                        texels = std::max(texels, mesh.info[p].texels / std::max(mesh.info[p].length * scale, 1e-3f));
                    heavy.push_back({ d, section.radius * scale, px * pixelAt(d), st.triangles, section.count, st.jobs, st.finest,
                        viewValid && seenOf(place, s), texels });
                }
            }
            std::sort(heavy.begin(), heavy.end(), [](const Heavy& a, const Heavy& b) { return a.triangles > b.triangles; });
            std::string line = "PathTracing: virtual geometry's heaviest sections (triangles, patches, jobs, finest N, nearest, radius, triangle wanted, texels a unit):";
            for (size_t i = 0; i < std::min<size_t>(heavy.size(), 10); ++i)
                line += fmt::format(" [{}K {}p {}j N{} d{:.0f} r{:.0f} w{:.2f} t{:.1f}{}]", heavy[i].triangles / 1000, heavy[i].patches, heavy[i].jobs,
                    1u << heavy[i].finest, heavy[i].d, heavy[i].radius, heavy[i].pixel, heavy[i].texels, heavy[i].seen ? " seen" : "");
            spdlog::info(line);
        }

        // The detail the room holds. At the level's first sections from the estimate (twice it, in octaves); then each
        // second from what the sections take: past 85% of the room an octave coarser, under 12% an octave finer (an
        // octave changes the triangles about four to six times: the next step lands inside the band). Octaves, as the
        // sections are built again only past an octave.
        if (!vgBiasSet && estimate > 0.0)
        {
            vgBiasSet = true;
            const double ratio = 2.0 * estimate / (0.6 * VirtualGeometryTriangles());
            vgBias = ratio > 1.0 ? std::min(std::exp2(std::ceil(std::log2(std::sqrt(static_cast<float>(ratio))))), 64.0f) : 1.0f;
            vgBiasFrame = frame.index;
            spdlog::info("PathTracing: virtual geometry starts at {:.2f} pixels a triangle (about {:.1f} M triangles near at {:.2f})",
                VirtualGeometryPixels() * vgBias, estimate / 1e6, px);
        }
        else if (vgBiasSet && frame.index >= vgBiasFrame + 60 && (stale == 0 || frame.index >= vgBiasFrame + 600))
        {
            // Once the last step's sections are built (what they take is then the room's answer to it)
            const double used = static_cast<double>(vgIndexRanges.used) / std::max(1u, VgIndexCapacity() / VgIndexUnit);
            const float next = used > 0.85 ? std::min(vgBias * 2.0f, 64.0f) : used < 0.12 ? std::max(vgBias * 0.5f, 1.0f) : vgBias;
            if (next != vgBias)
            {
                spdlog::info("PathTracing: virtual geometry at {:.2f} pixels a triangle ({:.0f}% of the room used)",
                    VirtualGeometryPixels() * next, used * 100.0);
                vgBias = next;
            }
            vgBiasFrame = frame.index;
        }

        // Places no longer listed
        for (auto it = vgPlaces.begin(); it != vgPlaces.end();)
        {
            if (frame.index > it->second.lastFrame + 300)
            {
                VgUnindexPlace(it->first, it->second);
                VgRetirePlace(it->second, frame.index);
                it = vgPlaces.erase(it);
            }
            else
                ++it;
        }

        // The level's preparation waits for the sections in view (VgPreparing)
        vgInViewUnbuilt = 0;
        for (const Candidate& c : candidates)
            vgInViewUnbuilt += c.place->inView && !c.built ? 1u : 0u;
        vgInViewFirst = std::max(vgInViewFirst, vgInViewUnbuilt);
        vgUpdatedFrame = frame.index;

        std::vector<uint8_t> jobs;
        std::vector<uint32_t> vertexMap, triangleMap, partnerWords;
        struct Built { VgPlace* place; uint32_t section; VgSection old; };
        std::vector<Built> committed;
        if (!candidates.empty())
        {
            // Those to be coarser first (they free room), then those not built, then those to be finer; the places in view
            // first, nearest first
            const auto rank = [](const Candidate& c)
            {
                return !c.built ? 1 : c.level > c.place->sections[c.section].level ? 0 : 2;
            };
            std::sort(candidates.begin(), candidates.end(), [&](const Candidate& a, const Candidate& b)
            {
                const int ra = rank(a), rb = rank(b);
                if (ra != rb)
                    return ra < rb;
                if (a.place->inView != b.place->inView)
                    return a.place->inView;
                return a.distance < b.distance;
            });
            // Room for one in view that does not fit: the farthest place out of every view (or not listed this frame)
            // gives its geometry up; it is built again as it comes into view (its room comes back frames later, as retired)
            uint32_t evictions = 0;
            // The room retired and not yet back (it comes back frames later): no more is given up while it covers the need
            uint64_t comingIndex = 0, comingVertex = 0;
            for (const VgRetired& r : vgRetired)
            {
                comingIndex += r.indexUnits;
                comingVertex += r.vertexUnits;
            }
            const auto evict = [&](const VgPlace* keep)
            {
                VgPlace* victim = nullptr;
                float farthest = -1.0f;
                for (auto& [key, other] : vgPlaces)
                {
                    if (&other == keep || !other.built || (other.inView && other.lastFrame == frame.index) ||
                        std::find(other.rebuilding.begin(), other.rebuilding.end(), uint8_t(1)) != other.rebuilding.end())
                        continue;   // in view, or a section of it diced this frame
                    const float d = other.lastFrame == frame.index ? other.distance : (std::numeric_limits<float>::max)();
                    if (d > farthest)
                    {
                        farthest = d;
                        victim = &other;
                    }
                }
                if (!victim)
                    return;
                for (const VgSection& vs : victim->sections)
                {
                    comingIndex += vs.indexUnits;
                    comingVertex += vs.vertexUnits;
                }
                VgRetirePlace(*victim, frame.index);
                std::fill(victim->edgeLog.begin(), victim->edgeLog.end(), uint8_t(0xFF));
                ++evictions;
            };

            // The edge's factor (log2): as built while the section beyond keeps its geometry, else as its distance asks
            const auto edgeLog = [&](const Candidate& c, const vg::Mesh& mesh, uint32_t e, uint32_t patch)
            {
                const vg::Edge& edge = mesh.edges[e];
                const uint32_t other = edge.patches[0] == patch ? edge.patches[1] : edge.patches[0];
                if (other != UINT32_MAX)
                {
                    const uint32_t s = c.mesh->patchSection[other];
                    if (s != c.section && c.place->sections[s].blas && !c.place->rebuilding[s] && c.place->edgeLog[e] != 0xFF)
                        return static_cast<uint32_t>(c.place->edgeLog[e]);
                }
                const Float3 a = VgToWorld(edge.pa, c.inst->localToWorld), b = VgToWorld(edge.pb, c.inst->localToWorld);
                const Float3 mid{ (a.x + b.x) * 0.5f, (a.y + b.y) * 0.5f, (a.z + b.z) * 0.5f };
                const float length = VgDistance(a, b);
                // The finer of its two sides' (both work it out alike)
                float factor = 8.0f;
                for (int k = 0; k < 2; ++k)
                    if (edge.patches[k] != UINT32_MAX)
                        factor = std::min(factor, viewFactor(*c.place, c.mesh->patchSection[edge.patches[k]], mid, length * 0.5f));
                const float pixel = pixelAt((VgDistance(mid, cam) - length * 0.5f) * factor);
                const bool curved = (edge.patches[0] != UINT32_MAX && (mesh.patches[edge.patches[0]].flags & (vg::PatchSmoothEdge * 7))) ||
                    (edge.patches[1] != UINT32_MAX && (mesh.patches[edge.patches[1]].flags & (vg::PatchSmoothEdge * 7)));
                return VgSegments(edge.texels, length, VgDepth(mesh) * MaxScale(c.inst->localToWorld), pixel, px, curved);
            };
            const auto interiorLog = [&](const Candidate& c, const vg::Mesh& mesh, uint32_t p, float scale)
            {
                if (mesh.patches[p].flags & vg::PatchFlat)
                    return 0u;
                const vg::PatchInfo& info = mesh.info[p];
                const Float3 center = VgToWorld(info.center, c.inst->localToWorld);
                const float d = VgDistance(center, cam) - info.radius * scale;
                const float pixel = pixelAt(std::max(d, 1.0f) * viewFactor(*c.place, c.section, center, info.radius * scale));
                return VgSegments(info.texels, info.length * scale, VgDepth(mesh) * scale, pixel, px,
                    (mesh.patches[p].flags & (vg::PatchSmoothEdge * 7)) != 0);
            };

            // The frame's choice, by an estimate of its triangles
            uint64_t estimate = 0;
            std::vector<const Candidate*> chosen;
            for (const Candidate& c : candidates)
            {
                if (chosen.size() == VgSectionsPerFrame)
                    break;
                const vg::Mesh& mesh = *c.mesh->mesh;
                const vg::Section& section = mesh.sections[c.section];
                const float scale = MaxScale(c.inst->localToWorld);
                uint64_t triangles = 0;
                for (uint32_t p = section.first; p < section.first + section.count; ++p)
                {
                    const uint32_t n = 1u << interiorLog(c, mesh, p, scale);
                    triangles += static_cast<uint64_t>(n) * n;
                }
                if (!chosen.empty() && estimate + triangles > VgTrianglesPerFrame)
                    break;
                estimate += triangles;
                chosen.push_back(&c);
                c.place->rebuilding[c.section] = 1;
            }

            // A patch's jobs: the patch whole, or near the camera M x M pieces (the cells of its grid of M segments a
            // side, vg.hlsl PIECE_*) each diced as its own distance asks, and its curtains as a job of their own. A large
            // patch was diced all as finely as its nearest point: a wall a few steps off took a triangle every few
            // texels to its far end. The patch's edges keep their factors (both patches beside them work them out
            // alike); an edge between two pieces has its own, the same from both.
            struct Piece { uint32_t n, word, fLogs, mips, interiorMip, vertices, triangles; };
            struct PatchPlan { uint32_t f[3], first, count, vertices, triangles; };
            std::vector<PatchPlan> plans;
            std::vector<Piece> pieces, trial;
            const auto planPatch = [&](const Candidate& c, const vg::Mesh& mesh, uint32_t p, float scale, PatchPlan& plan)
            {
                const vg::Patch& patch = mesh.patches[p];
                const vg::PatchInfo& info = mesh.info[p];
                const bool curved = (patch.flags & (vg::PatchSmoothEdge * 7)) != 0;
                const bool flat = (patch.flags & vg::PatchFlat) != 0;
                const float depth = VgDepth(mesh) * scale;
                // How far the relief (and a bulge) can be from the flat triangle
                const float margin = depth + (curved ? 0.125f * info.length * scale : 0.0f);
                Float3 corner[3];
                float edgeTexels[3];
                for (int e = 0; e < 3; ++e)
                {
                    const vg::Edge& edge = mesh.edges[info.edges[e]];
                    corner[e] = VgToWorld(edge.a == patch.points[e] ? edge.pa : edge.pb, c.inst->localToWorld);
                    edgeTexels[e] = edge.texels;
                }
                const auto at = [&](uint32_t x, uint32_t y, uint32_t m)
                {
                    const float u = static_cast<float>(x) / static_cast<float>(m), v = static_cast<float>(y) / static_cast<float>(m);
                    return VgAdd(VgAdd(VgMul(corner[0], 1.0f - u - v), VgMul(corner[1], u)), VgMul(corner[2], v));
                };
                const auto segments = [&](float texels, float length, float d, const Float3& point, float r)
                {
                    const float pixel = pixelAt(std::max(d - margin, 1.0f) * viewFactor(*c.place, c.section, point, r + margin));
                    return VgSegments(texels, length, depth, pixel, px, curved);
                };
                // The pieces at M = 2^L, and what they cost
                const auto evaluate = [&](uint32_t L, std::vector<Piece>& out)
                {
                    const uint32_t m = 1u << L;
                    out.clear();
                    uint64_t cost = 0;
                    for (uint32_t j = 0; j < m; ++j)
                        for (uint32_t i = 0; i + j < m; ++i)
                            for (uint32_t down = 0; down < 2; ++down)
                            {
                                if (down && i + j + 2 > m)
                                    continue;
                                uint32_t q[3][2];
                                if (!down)
                                {
                                    q[0][0] = i;     q[0][1] = j;
                                    q[1][0] = i + 1; q[1][1] = j;
                                    q[2][0] = i;     q[2][1] = j + 1;
                                }
                                else
                                {
                                    q[0][0] = i + 1; q[0][1] = j + 1;
                                    q[1][0] = i;     q[1][1] = j + 1;
                                    q[2][0] = i + 1; q[2][1] = j;
                                }
                                const Float3 w0 = at(q[0][0], q[0][1], m), w1 = at(q[1][0], q[1][1], m), w2 = at(q[2][0], q[2][1], m);
                                const Float3 centre = VgMul(VgAdd(VgAdd(w0, w1), w2), 1.0f / 3.0f);
                                const float radius = std::max({ VgDistance(centre, w0), VgDistance(centre, w1), VgDistance(centre, w2) });
                                Piece piece{};
                                uint32_t n = flat ? 0u : segments(info.texels / static_cast<float>(m), info.length * scale / static_cast<float>(m),
                                    VgTriangleDistance(cam, w0, w1, w2), centre, radius);
                                for (uint32_t e = 0; e < 3; ++e)
                                {
                                    const uint32_t* a = q[e];
                                    const uint32_t* b = q[(e + 1) % 3];
                                    const int onPatch = a[1] == 0 && b[1] == 0 ? 0 : a[0] + a[1] == m && b[0] + b[1] == m ? 1 :
                                        a[0] == 0 && b[0] == 0 ? 2 : -1;
                                    if (onPatch >= 0)
                                    {
                                        // The patch edge's points in its stretch: at least as many segments
                                        n = std::max(n, plan.f[onPatch] > L ? plan.f[onPatch] - L : 0u);
                                        continue;
                                    }
                                    // Between two pieces: from its lower end (as vg.hlsl), so both work out the same
                                    const bool aLow = a[1] * 16 + a[0] < b[1] * 16 + b[0];
                                    const Float3 lo = aLow ? at(a[0], a[1], m) : at(b[0], b[1], m);
                                    const Float3 hi = aLow ? at(b[0], b[1], m) : at(a[0], a[1], m);
                                    const float len = VgDistance(lo, hi);
                                    const uint32_t f = flat ? 0u : segments(edgeTexels[e] / static_cast<float>(m), len,
                                        VgSegmentDistance(cam, lo, hi), VgLerp(lo, hi, 0.5f), len * 0.5f);
                                    piece.fLogs |= f << (5 * e);
                                    piece.mips |= std::min(VgLogFloor(edgeTexels[e] / static_cast<float>(m) / static_cast<float>(1u << f)), mesh.topMip) << (8 * e);
                                    n = std::max(n, f);
                                }
                                n = std::min(n, VgMaxLog);
                                const uint32_t segs = 1u << n;
                                piece.n = n;
                                piece.word = L | (i << 2) | (j << 5) | (down ? VgPieceDown : 0u) | (L > 0 ? VgPieceNoCurtain : 0u);
                                piece.interiorMip = std::min(VgLogFloor(info.texels / static_cast<float>(m) / static_cast<float>(segs)), mesh.topMip);
                                piece.vertices = (segs + 1) * (segs + 2) / 2;
                                piece.triangles = segs * segs;
                                cost += piece.triangles + VgPieceCost;
                                out.push_back(piece);
                            }
                    return cost;
                };

                std::vector<Piece> best;
                uint64_t bestCost = evaluate(0, best);
                if (!flat && best[0].n >= VgPieceFromLog)
                    for (uint32_t L = 1; L <= VgMaxPieceLog; ++L)
                    {
                        const uint64_t cost = evaluate(L, trial);
                        if (cost * 5 >= bestCost * 4)
                            break;   // under a fifth less: not worth the pieces
                        bestCost = cost;
                        best.swap(trial);
                    }
                // The pieces' corners inside the patch: one mip for all (the finest of theirs)
                if (best.size() > 1)
                {
                    uint32_t cornerMip = mesh.topMip;
                    for (const Piece& piece : best)
                        cornerMip = std::min(cornerMip, piece.interiorMip);
                    for (Piece& piece : best)
                        piece.word |= cornerMip << 16;
                }
                // Its curtains
                if (best.size() > 1)
                {
                    Piece curtains{};
                    curtains.word = VgPieceNoGrid;
                    for (int e = 0; e < 3; ++e)
                        if ((patch.flags & (vg::PatchCurtain << e)) && !flat && !(VirtualGeometryProbe() & 4u))
                        {
                            curtains.vertices += 2 * ((1u << plan.f[e]) + 1);
                            curtains.triangles += 2 * (1u << plan.f[e]);
                        }
                    if (curtains.triangles > 0)
                        best.push_back(curtains);
                }
                else
                {
                    if (VirtualGeometryProbe() & 4u)
                        best[0].word |= VgPieceNoCurtain;   // probe: its curtains left out (vg.hlsl Curtain)
                    for (int e = 0; e < 3; ++e)
                        if ((patch.flags & (vg::PatchCurtain << e)) && !flat && !(VirtualGeometryProbe() & 4u))
                        {
                            best[0].vertices += 2 * ((1u << plan.f[e]) + 1);
                            best[0].triangles += 2 * (1u << plan.f[e]);
                        }
                }
                plan.first = static_cast<uint32_t>(pieces.size());
                plan.count = static_cast<uint32_t>(best.size());
                plan.vertices = plan.triangles = 0;
                for (const Piece& piece : best)
                {
                    plan.vertices += piece.vertices;
                    plan.triangles += piece.triangles;
                    pieces.push_back(piece);
                }
            };
            bool full = false, coarser = false;
            for (const Candidate* cp : chosen)
            {
                const Candidate& c = *cp;
                const vg::Mesh& mesh = *c.mesh->mesh;
                const vg::Section& section = mesh.sections[c.section];
                const float scale = MaxScale(c.inst->localToWorld);
                plans.assign(section.count, {});
                pieces.clear();
                uint32_t vertices = 0, triangles = 0;
                const uint64_t coarse = viewValid && seenOf(*c.place, c.section) ? coarseNow(mesh, section, c.inst->localToWorld, scale) : 0;
                uint32_t trianglesCoarse = 0;
                for (uint32_t k = 0; k < section.count; ++k)
                {
                    const uint32_t p = section.first + k;
                    const vg::PatchInfo& info = mesh.info[p];
                    PatchPlan& plan = plans[k];
                    for (int e = 0; e < 3; ++e)
                        plan.f[e] = edgeLog(c, mesh, info.edges[e], p);
                    planPatch(c, mesh, p, scale, plan);
                    vertices += plan.vertices;
                    triangles += plan.triangles;
                    trianglesCoarse += k < 64 && (coarse >> k & 1) ? plan.triangles : 0u;
                }
                uint32_t finest = 0;
                for (const Piece& piece : pieces)
                    finest = std::max(finest, piece.word & VgPieceNoGrid ? 0u : piece.n);

                VgSection next;
                next.vertices = vertices;
                next.triangles = triangles;
                next.coarse = coarse;
                next.trianglesCoarse = trianglesCoarse;
                next.jobs = static_cast<uint32_t>(pieces.size());
                next.finest = finest;
                next.level = c.level;
                next.bias = vgBias;
                next.partnerGen = c.place->partnerGen;
                next.vertexUnits = (vertices + VgVertexUnit - 1) / VgVertexUnit;
                next.indexUnits = (triangles * 4 + VgIndexUnit - 1) / VgIndexUnit;
                const VgSection& was = c.place->sections[c.section];
                const bool toCoarser = was.blas && c.level > was.level;
                const double share = toCoarser ? 1.0 : c.place->inView ? VgRoomInView : VgRoomHidden;
                bool ok = static_cast<double>(vgVertexRanges.used + next.vertexUnits) <= share * (VgVertexCapacity() / VgVertexUnit) &&
                    static_cast<double>(vgIndexRanges.used + next.indexUnits) <= share * (VgIndexCapacity() / VgIndexUnit);
                const bool underShare = ok;
                ok = ok && vgVertexRanges.Allocate(next.vertexUnits, next.vertexFirst);
                if (ok && !vgIndexRanges.Allocate(next.indexUnits, next.indexFirst))
                {
                    vgVertexRanges.Free(next.vertexFirst, next.vertexUnits);
                    ok = false;
                }
                if (ok)
                {
                    D3D12_RAYTRACING_GEOMETRY_DESC desc{};
                    desc.Type = D3D12_RAYTRACING_GEOMETRY_TYPE_TRIANGLES;
                    desc.Flags = D3D12_RAYTRACING_GEOMETRY_FLAG_NONE;
                    desc.Triangles.VertexBuffer.StartAddress = vertexArena.Va() + next.VertexBytes();
                    desc.Triangles.VertexBuffer.StrideInBytes = VgVertexBytes;
                    desc.Triangles.VertexFormat = DXGI_FORMAT_R32G32B32_FLOAT;
                    desc.Triangles.VertexCount = vertices;
                    desc.Triangles.IndexBuffer = indexArena.Va() + static_cast<uint64_t>(next.IndexWords()) * 4;
                    desc.Triangles.IndexFormat = DXGI_FORMAT_R32_UINT;
                    desc.Triangles.IndexCount = triangles * 3;
                    next.blas = QueueBuild(desc, false, true, nullptr, triangles);
                    if (next.blas)
                        next.blasRange = std::exchange(reliefBlasNew, BlasRange{});
                    else
                    {
                        vgVertexRanges.Free(next.vertexFirst, next.vertexUnits);
                        vgIndexRanges.Free(next.indexFirst, next.indexUnits);
                        ok = false;
                    }
                }
                if (!ok)
                {
                    full = true;
                    VgSection& state = c.place->sections[c.section];
                    if (toCoarser && !c.place->inView)
                    {
                        // Out of view, to be coarser and no room even for that: its old geometry goes (its place flat in
                        // the bounces until it is built again), so the room comes back
                        VgRetire(state, frame.index);
                        --c.place->built;
                        continue;
                    }
                    // In view: never flat. Its old geometry kept until the new one fits (the sections after it take their
                    // edges with it as built); room taken from a place out of view, only when its share is what stops it
                    // (not a range too long for the room's gaps: giving up places would not make one), and not while the
                    // room on its way back covers it
                    if (c.place->inView && !underShare && evictions < VgEvictionsPerFrame &&
                        (comingIndex < next.indexUnits || comingVertex < next.vertexUnits))
                        evict(c.place);
                    c.place->rebuilding[c.section] = 0;
                    continue;
                }

                // Its jobs
                uint32_t firstVertex = 0, firstTriangle = 0;
                for (uint32_t k = 0; k < section.count; ++k)
                {
                    const uint32_t p = section.first + k;
                    const PatchPlan& plan = plans[k];
                    const vg::PatchInfo& info = mesh.info[p];
                    uint32_t edgeMips = 0;
                    for (int e = 0; e < 3; ++e)
                    {
                        const float texels = mesh.edges[info.edges[e]].texels;
                        edgeMips |= std::min(VgLogFloor(texels / static_cast<float>(1u << plan.f[e])), mesh.topMip) << (8 + 8 * e);
                    }
                    // Its parent's partner records (vg.hlsl Partner), after the groups' maps: one copy for its jobs
                    uint32_t partnerFirst = 0, partnerCount = 0;
                    if (const auto pr = c.place->partnerOf.find(mesh.patches[p].parent); VirtualGeometryJoin() && pr != c.place->partnerOf.end())
                    {
                        partnerFirst = static_cast<uint32_t>(partnerWords.size() / VgPartnerWords);
                        partnerCount = pr->second.second;
                        const auto first = c.place->partnerWords.begin() + static_cast<ptrdiff_t>(pr->second.first) * VgPartnerWords;
                        partnerWords.insert(partnerWords.end(), first, first + static_cast<ptrdiff_t>(pr->second.second) * VgPartnerWords);
                    }
                    for (uint32_t q = plan.first; q < plan.first + plan.count; ++q)
                    {
                        const Piece& piece = pieces[q];
                        uint32_t job[VgJobWords]{};
                        job[0] = c.mesh->PatchAt() + p * static_cast<uint32_t>(sizeof(vg::Patch));
                        job[1] = c.mesh->CornerAt();
                        std::memcpy(&job[2], &mesh.scale, 4);
                        std::memcpy(&job[3], &mesh.floorHeight, 4);
                        job[4] = ReliefFor(*c.inst)->map.slot;
                        job[5] = piece.n | (plan.f[0] << 5) | (plan.f[1] << 10) | (plan.f[2] << 15);
                        job[6] = piece.interiorMip | edgeMips;
                        job[7] = next.VertexBytes() + firstVertex * VgVertexBytes;
                        job[8] = firstVertex;
                        job[9] = next.IndexWords() + firstTriangle * 3;
                        job[10] = next.IndexWords() + triangles * 3 + firstTriangle;
                        job[11] = piece.vertices;
                        job[12] = piece.triangles;
                        job[13] = partnerFirst;
                        job[14] = partnerCount;
                        job[15] = piece.word;
                        job[16] = piece.fLogs;
                        job[17] = piece.mips;
                        const uint32_t index = static_cast<uint32_t>(jobs.size() / VgJobBytes);
                        jobs.insert(jobs.end(), reinterpret_cast<const uint8_t*>(job), reinterpret_cast<const uint8_t*>(job) + VgJobBytes);
                        for (uint32_t item = 0; item < piece.vertices; item += 64)
                        {
                            vertexMap.push_back(index);
                            vertexMap.push_back(item);
                        }
                        for (uint32_t item = 0; item < piece.triangles; item += 64)
                        {
                            triangleMap.push_back(index);
                            triangleMap.push_back(item);
                        }
                        firstVertex += piece.vertices;
                        firstTriangle += piece.triangles;
                    }
                    for (int e = 0; e < 3; ++e)
                        c.place->edgeLog[info.edges[e]] = static_cast<uint8_t>(plan.f[e]);
                }

                VgSection& state = c.place->sections[c.section];
                if (!state.blas)
                    ++c.place->built;
                else if (c.level > state.level)
                    coarser = true;
                // The old geometry retired once the new one's jobs are uploaded (else it stays)
                committed.push_back({ c.place, c.section, state });
                state = next;
            }
            for (const Candidate* cp : chosen)
                cp->place->rebuilding[cp->section] = 0;
            if (full && !std::exchange(vgRoomLogged, true))
            {
                spdlog::warn("PathTracing: virtual geometry full ({} of {} K triangles' indices, {} of {} K vertices, {} MB of "
                    "acceleration structures) at {:.2f} pixels a triangle; coarser ones make room",
                    static_cast<uint64_t>(vgIndexRanges.used) * VgIndexUnit / 4000, VirtualGeometryTriangles() / 1000,
                    static_cast<uint64_t>(vgVertexRanges.used) * VgVertexUnit / 1000, VgVertexCapacity() / 1000, reliefBlasBytes >> 20,
                    VirtualGeometryPixels() * vgBias);
            }
        }

        TimeStamp(list, Stamp_VgBegin);
        if (!jobs.empty())
        {
            // The jobs and the groups' maps, read from an upload page
            const uint64_t mapBytes = (vertexMap.size() + triangleMap.size()) * 4;
            const uint32_t partnerBase = static_cast<uint32_t>(jobs.size() + mapBytes);
            D3D12_GPU_VIRTUAL_ADDRESS va = 0;
            uint8_t* space = UploadSpace(jobs.size() + mapBytes + partnerWords.size() * 4, va);
            if (space)
            {
                std::memcpy(space, jobs.data(), jobs.size());
                std::memcpy(space + jobs.size(), vertexMap.data(), vertexMap.size() * 4);
                std::memcpy(space + jobs.size() + vertexMap.size() * 4, triangleMap.data(), triangleMap.size() * 4);
                if (!partnerWords.empty())
                    std::memcpy(space + partnerBase, partnerWords.data(), partnerWords.size() * 4);
                Transition(list, vertexArena, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
                Transition(list, indexArena, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
                UavBarrier(list);
                list->SetComputeRootSignature(VgRootSignature());
                list->SetComputeRootUnorderedAccessView(1, vertexArena.Va());
                list->SetComputeRootUnorderedAccessView(2, indexArena.Va());
                list->SetComputeRootShaderResourceView(3, vgData.Va());
                list->SetComputeRootShaderResourceView(4, va);
                list->SetComputeRootDescriptorTable(5, GpuHandle(TextureBase));
                const auto dice = [&](bool triangles, uint32_t mapOffset, uint32_t groups)
                {
                    list->SetPipelineState(VgPipeline(triangles));
                    for (uint32_t first = 0; first < groups; first += MaxVgGroups)
                    {
                        const uint32_t count = std::min(groups - first, MaxVgGroups);
                        // vg.hlsl DICE_*: what the dicing does
                        const uint32_t constants[4]{ mapOffset + first * 8, count, VirtualGeometryCorners() ? 1u : 0u, partnerBase };
                        list->SetComputeRoot32BitConstants(0, 4, constants, 0);
                        list->Dispatch(count, 1, 1);
                    }
                };
                dice(false, static_cast<uint32_t>(jobs.size()), static_cast<uint32_t>(vertexMap.size() / 2));
                dice(true, static_cast<uint32_t>(jobs.size() + vertexMap.size() * 4), static_cast<uint32_t>(triangleMap.size() / 2));
                UavBarrier(list);
                for (Built& b : committed)
                    VgRetire(b.old, frame.index);
            }
            else
            {
                // No upload space: the new sections' geometry is not written, so they are not built either; the old
                // geometry stays (a section not built before goes back to not built)
                pending.clear();
                for (Built& b : committed)
                {
                    VgSection& state = b.place->sections[b.section];
                    VgRetire(state, frame.index);
                    state = b.old;
                    if (!state.blas)
                        --b.place->built;
                }
                committed.clear();
            }
        }
        TimeStamp(list, Stamp_VgDiced);
        FlushBuilds(list);
        TimeStamp(list, Stamp_VgBuilt);
        const double updateMs = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - partnerStart).count();
        if (updateMs > 20.0 && frame.index >= vgUpdateSlowLogged + 60)
        {
            vgUpdateSlowLogged = frame.index;
            spdlog::info("PathTracing: virtual geometry update took {:.1f} ms (partners {:.1f} ms), {} jobs, {} candidates",
                updateMs, partnerMs, jobs.size() / VgJobBytes, candidates.size());
        }

        uint64_t diced = 0;
        for (const Built& b : committed)
            diced += b.place->sections[b.section].triangles;
        if (diced && frame.index >= vgDicedLogged + 300)
        {
            vgDicedLogged = frame.index;
            uint32_t active = 0;
            for (const auto& [key, place] : vgPlaces)
                active += place.active ? 1 : 0;
            spdlog::info("PathTracing: virtual geometry diced {} sections ({} K triangles) this frame at {:.2f} pixels a triangle; "
                "{} of {} places near ({} K patches, {} K in view), {} M of {} M triangles' room used", committed.size(), diced / 1000, px * vgBias,
                active, vgPlaces.size(), floorPatches / 1000, inView / 1000,
                (static_cast<uint64_t>(vgIndexRanges.used) * VgIndexUnit / 4) / 1000000, VirtualGeometryTriangles() / 1000000);
        }
    }

    // The frame's virtual geometry work, after the relief builds; its three GPU stamps always
    void UpdateVirtualGeometry(List* list, const Frame& frame)
    {
        if (!VirtualGeometryEnabled() || !vgData.resource)
        {
            TimeStamp(list, Stamp_VgBegin);
            TimeStamp(list, Stamp_VgDiced);
            TimeStamp(list, Stamp_VgBuilt);
            return;
        }
        const Timing::Span span(Timing::Cpu_VirtualGeometry);
        VgCollect(frame);
        VgFinish(list);
        VgAsk(list, frame);
        VgUpdate(list, frame);
    }

    void VgReset()
    {
        vgCancel.store(true);
        VgJoin();
        vgCancel.store(false);
        vgHold.store(false);
        vgBatch.reset();
        vgCache.reset();
        if (vgReadback.resource)
            Release(vgReadback);
        vgRequests.clear();
        vgMeshes.clear();
        vgAsked.clear();
        vgPlaces.clear();
        vgEdgeGrid.clear();
        vgRetired.clear();
        vgUploads.clear();
        vgDraws.clear();
        vgSeenTables.clear();
        vgBatches = 0;
        vgReliefSeen = UINT32_MAX;
        vgQuietSince = 0;
        vgInViewUnbuilt = vgInViewFirst = 0;
        vgUpdatedFrame = 0;
        vgBias = 1.0f;
        vgBiasSet = false;
        vgBiasFrame = 0;
        vgFullLogged = false;
        vgRoomLogged = false;
        vgDicedLogged = 0;
        const bool on = VirtualGeometryEnabled();
        vgDataRanges.Reset(on ? static_cast<uint32_t>(VgDataBytes / VgDataUnit) : 0);
        vgVertexRanges.Reset(on ? VgVertexCapacity() / VgVertexUnit : 0);
        vgIndexRanges.Reset(on ? VgIndexCapacity() / VgIndexUnit : 0);
    }

    bool InWorldSpace(const Float4x4& transform)
    {
        for (size_t row = 0; row < 4; ++row)
            for (size_t column = 0; column < 4; ++column)
                if (transform.m[row][column] != (row == column ? 1.f : 0.f))
                    return false;
        return true;
    }

    // A remembered mesh an actor places (a swinging lamp) that the game does not draw this frame (out of view) moves on with
    // its actor: from where the actor stood when the game last drew it to where it stands now
    void FollowActors(const Frame& frame)
    {
        if (frame.actorPoses.empty())
            return;
        std::unordered_map<const void*, const Float4x4*> poses;
        for (const auto& a : frame.actorPoses)
            poses.emplace(a.actor, &a.pose);
        for (auto& inst : worldInstances)
        {
            if (!inst.actor || inst.lastSeenFrame >= frame.index)
                continue;
            const auto it = poses.find(inst.actor);
            if (it == poses.end())
                continue;
            const auto& then = inst.actorPose.m;
            const auto& now = it->second->m;
            // Out of the actor's frame as it was, into it as it is (row vectors)
            Float4x4 d{};
            for (int i = 0; i < 3; ++i)
                for (int j = 0; j < 3; ++j)
                    d.m[i][j] = then[0][i] * now[0][j] + then[1][i] * now[1][j] + then[2][i] * now[2][j];
            for (int j = 0; j < 3; ++j)
                d.m[3][j] = now[3][j] - (then[3][0] * d.m[0][j] + then[3][1] * d.m[1][j] + then[3][2] * d.m[2][j]);
            d.m[3][3] = 1.0f;
            Float4x4 moved{};
            const auto& placed = inst.placedLocalToWorld.m;
            for (int i = 0; i < 4; ++i)
                for (int j = 0; j < 4; ++j)
                    moved.m[i][j] = placed[i][0] * d.m[0][j] + placed[i][1] * d.m[1][j] + placed[i][2] * d.m[2][j] +
                        placed[i][3] * d.m[3][j];
            inst.prevLocalToWorld = inst.localToWorld;
            inst.localToWorld = moved;
            inst.worldAnchor = { moved.m[3][0], moved.m[3][1], moved.m[3][2] };
        }
    }

    void RememberWorldInstance(const Instance& instance)
    {
        const auto existing = worldByKey.find(instance.instanceKey);
        if (existing != worldByKey.end())
        {
            *existing->second = instance;
            worldInstances.splice(worldInstances.begin(), worldInstances, existing->second);
            return;
        }
        if (worldInstances.size() == MaxStatics)
        {
            worldByKey.erase(worldInstances.back().instanceKey);
            worldInstances.pop_back();
        }
        worldInstances.push_front(instance);
        worldByKey.emplace(instance.instanceKey, worldInstances.begin());
    }

    struct SeenRigid
    {
        D3D12_GPU_VIRTUAL_ADDRESS blas;
        uint64_t                  instanceKey;
        Float3                    anchor;
    };

    bool AnchorInViewFrustum(const Camera& cam, const Float3& p)
    {
        const auto& v = cam.worldToView.m;
        const float vx = p.x * v[0][0] + p.y * v[1][0] + p.z * v[2][0] + v[3][0];
        const float vy = p.x * v[0][1] + p.y * v[1][1] + p.z * v[2][1] + v[3][1];
        const float vz = p.x * v[0][2] + p.y * v[1][2] + p.z * v[2][2] + v[3][2];
        if (vz < 15.0f || vz > 2400.0f)
            return false;
        const auto& pr = cam.viewToClip.m;
        const float cx = vx * pr[0][0] + vy * pr[1][0] + vz * pr[2][0] + pr[3][0];
        const float cy = vx * pr[0][1] + vy * pr[1][1] + vz * pr[2][1] + pr[3][1];
        const float cw = vx * pr[0][3] + vy * pr[1][3] + vz * pr[2][3] + pr[3][3];
        if (cw <= 1e-4f)
            return false;
        return std::abs(cx / cw) < 0.92f && std::abs(cy / cw) < 0.92f;
    }

    // Drops remembered geometry that is gone. A survey (pt_capture.cpp) lists all there is: what neither it nor the
    // game's view had in its frame is gone. Otherwise a static mesh is gone when its mesh shows up close by at a new
    // place (a door swung, a lamp moved: seenRigid holds only placements not remembered before, so a row of the same
    // mesh keeps its members the camera does not see), or when it is not drawn in the view frustum (destroyed, shot out,
    // picked up). The engine culls in-view geometry by zones and portals too, so the survey's geometry is exempt from
    // that, but for glowing meshes: a shot-out light has to go at once.
    void EvictGoneInstances(const Frame& frame, const std::vector<SeenRigid>& seenRigid, bool surveyed)
    {
        std::unordered_set<const void*> placers;
        for (const auto& a : frame.actorPoses)
            placers.insert(a.actor);
        for (auto it = worldInstances.begin(); it != worldInstances.end(); )
        {
            const auto& inst = *it;
            const bool present = inst.lastSeenFrame >= frame.index || inst.surveyFrame >= frame.index;
            bool evict = false;
            if (present)
                evict = false;
            else if (surveyed)
                evict = true;
            else if (!inst.inWorldSpace)
            {
                for (const auto& s : seenRigid)
                {
                    if (s.blas == inst.geometry.blas && s.instanceKey != inst.instanceKey)
                    {
                        const float dx = s.anchor.x - inst.worldAnchor.x;
                        const float dy = s.anchor.y - inst.worldAnchor.y;
                        const float dz = s.anchor.z - inst.worldAnchor.z;
                        if (dx * dx + dy * dy + dz * dz < 260.0f * 260.0f)
                        {
                            // The moved copy is the same mesh: it is in the survey if this one was
                            if (const auto moved = worldByKey.find(s.instanceKey); moved != worldByKey.end())
                                moved->second->surveyFrame = std::max(moved->second->surveyFrame, inst.surveyFrame);
                            evict = true;
                            break;
                        }
                    }
                }
                const bool isEmissive = (inst.emissive.x + inst.emissive.y + inst.emissive.z) > 0.05f || inst.emissiveMaskScale > 0.01f;
                // Glass and water the game drew, then stops drawing in view, are gone (a shot out window): camera rays
                // see surveyed glass the game has not drawn (WriteInstance)
                const bool goneGlass = inst.translucent && inst.lastSeenFrame != 0;
                const uint64_t graceFrames = isEmissive || goneGlass ? 2u : 8u;
                const bool inSurvey = inst.surveyFrame != 0 && inst.surveyFrame == lastSurveyFrame && !isEmissive && !goneGlass;
                // A lamp's glowing mesh the game skips (behind a wall, too far) is still there: it goes with its actor
                const bool lamp = (inst.unlit || inst.glow) && !inst.translucent;
                if (!evict && !inSurvey && !lamp && frame.index > inst.lastSeenFrame + graceFrames &&
                    AnchorInViewFrustum(frame.camera, inst.worldAnchor))
                    evict = true;
                if (!evict && inst.actor && !placers.empty() && !placers.contains(inst.actor))
                    evict = true;
            }

            if (evict)
            {
                worldByKey.erase(inst.instanceKey);
                it = worldInstances.erase(it);
            }
            else
            {
                ++it;
            }
        }
    }

    // Buildings' outside walls, by the game's material names (Build*, Windows*): where the game reflects its cubemap on
    // them, a window pane with a room behind it (pt_primary.hlsl InteriorRoom)
    bool IsFacade(const DrawPacket& draw)
    {
        const std::string_view name = draw.materialName;
        return !draw.dynamic && !draw.palette && (name.starts_with("Build") || name.starts_with("Windows"));
    }

    // Room surfaces from the level's own interior materials, by their names' prefixes: walls, floor, ceiling
    constexpr std::string_view RoomPrefixes[3]{ "WallPaint", "Floor", "Ceiling" };

    Instance MakeInstance(const DrawPacket& draw, const Geometry& g, uint64_t frameIndex)
    {
        Instance inst;
        inst.instanceKey = draw.instanceKey;
        inst.lastSeenFrame = frameIndex;
        inst.materialHash = draw.materialHash;
        inst.materialName = draw.materialName;
        inst.facade = IsFacade(draw);
        inst.inWorldSpace = InWorldSpace(draw.localToWorld);
        inst.worldAnchor = { draw.localToWorld.m[3][0], draw.localToWorld.m[3][1], draw.localToWorld.m[3][2] };
        inst.geometry = g;
        inst.localToWorld = draw.localToWorld;
        inst.prevLocalToWorld = draw.localToWorld;
        inst.albedo = draw.albedo;
        inst.normalMap = draw.normalMap;
        inst.specularMap = draw.specularMap;
        inst.emissiveMap = draw.emissiveMap;
        inst.heightMap = draw.heightMap;
        inst.heightScale = draw.heightScale;
        inst.parallax = draw.parallax;
        inst.tint = draw.tint;
        inst.uvRowU = draw.texcoordU;
        inst.uvRowV = draw.texcoordV;
        inst.normalUvRowU = draw.normalUvU;
        inst.normalUvRowV = draw.normalUvV;
        inst.normalUvFromPosition = draw.normalUvFromPosition;
        inst.environmentPasses = draw.environmentPasses;
        inst.emissive = draw.emissive;
        inst.emissiveMaskScale = draw.emissiveMaskScale;
        inst.unlit = draw.unlit;
        inst.unlitColour = draw.unlitColour;
        inst.glow = draw.glow;
        inst.glowOnly = draw.glowOnly;
        inst.glowParticle = draw.glowParticle;
        inst.glowSideFade = draw.glowSideFade;
        inst.glowColour = draw.glowColour;
        inst.glowTexture = draw.glowTexture;
        inst.actor = draw.actor;
        inst.actorPose = draw.actorPose;
        inst.placedLocalToWorld = draw.localToWorld;
        inst.specularStrength = draw.specularStrength;
        inst.specularExponent = draw.specularExponent;
        inst.specularColor = draw.specularColor;
        inst.envFresnel = draw.envFresnel;
        inst.specularMaskScale = draw.specularMaskScale;
        inst.specularExponentScale = draw.specularExponentScale;
        inst.envReflectivity = draw.envReflectivity;
        // Glass the level lists as its water (WaterMeshes): deep water, as the game's beach water beside it
        const bool levelWater = draw.blend == Blend::Translucent && Water::LevelWater(draw.materialName);
        inst.wetness = levelWater ? 1.0f : draw.wetness;
        inst.deepWater = draw.deepWater || levelWater;
        inst.specularChannel = draw.specularChannel;
        inst.materialType = draw.palette ? 1u : draw.materialType;
        inst.receiverMask = draw.palette ? CharacterReceiver : WorldReceiver;
        inst.masked = draw.blend == Blend::Masked;
        inst.translucent = draw.blend == Blend::Translucent;
        inst.decal = draw.blend == Blend::Decal;
        inst.mirror = draw.mirror;
        inst.twoSided = draw.twoSided && !draw.palette;
        inst.sky = draw.sky;
        inst.skyDome = draw.sky && draw.skyDome;
        inst.skyGlow = inst.skyDome && draw.skyGlow;
        inst.skyFog = draw.sky && draw.skyFog;
        inst.vertexColour = draw.color.type != D3DDECLTYPE_UNUSED && !draw.palette && !draw.sky;
        inst.alphaRef = draw.alphaRef;
        inst.layerGroup = draw.layerGroup;
        inst.layerOrder = draw.layerOrder;
        inst.glassLighting = draw.glassLighting;
        inst.glassAmbient = draw.glassAmbient;
        inst.glassLights = draw.glassLights;
        return inst;
    }

    // Where an instance stands among the glass materials the game layers over one surface (same mesh, same place: the
    // lighthouse beach's waves). Rays find only the layer drawn last; each layer names the one drawn before it, which
    // pt_primary.hlsl composites under it at the same hit, as the game's blending stacks them.
    struct GlassLayer
    {
        uint32_t next = ~0u;    // the record of the layer under this one
        bool     under = false; // not the top layer: out of every ray mask
    };

    std::vector<GlassLayer> LinkGlassLayers()
    {
        std::vector<GlassLayer> layers(submittedInstances.size());
        std::unordered_map<uint64_t, std::vector<uint32_t>> groups;
        for (uint32_t i = 0; i < submittedInstances.size(); ++i)
        {
            const Instance& inst = *submittedInstances[i];
            if (inst.translucent && inst.layerGroup != 0)
                groups[inst.layerGroup].push_back(i);
        }
        for (auto& [group, members] : groups)
        {
            if (members.size() < 2)
                continue;
            std::sort(members.begin(), members.end(), [&](uint32_t a, uint32_t b)
                { return submittedInstances[a]->layerOrder > submittedInstances[b]->layerOrder; });
            for (size_t k = 0; k < members.size(); ++k)
            {
                layers[members[k]].next = k + 1 < members.size() ? members[k + 1] : ~0u;
                layers[members[k]].under = k > 0;
            }
        }
        return layers;
    }

    // drawn: the game drew it this frame. Remembered geometry it did not draw (culled, or hidden from the camera)
    // still casts shadows and shows in bounces and reflections, but camera rays pass it by.
    // elsewhere: a remembered stand-in the game is not drawing now, which no ray sees.
    // standIns: the TLAS entries after the frame's `count` instances, the flat meshes of those traced as relief
    void WriteInstance(uint32_t index, const Instance& inst, bool drawn, bool elsewhere, const GlassLayer& layer, uint32_t count,
        uint32_t& standIns)
    {
        // A mesh whose normal map shows depth traces that relief (UpdateRelief)
        const ReliefMesh* relief = standIns < MaxReliefStandIns ? ReliefFor(inst) : nullptr;
        // With virtual geometry, relief only once its place's sections are all built; flat until then
        const VgPlace* vgPlace = nullptr;
        if (VirtualGeometryEnabled())
        {
            relief = ReliefFor(inst);
            vgPlace = relief ? VgPlaceFor(inst) : nullptr;
            if (!vgPlace)
                relief = nullptr;
        }
        if (drawn && LooseLogOn())
        {
            const std::string status = ReliefStatus(inst, standIns >= MaxReliefStandIns);
            if (reliefStatusLogged.insert(inst.materialName + '|' + std::to_string(inst.geometry.indexCount) + '|' + status).second)
            {
                const LooseMaterial* l = LooseFor(inst);
                spdlog::info("PathTracing: drawn {} ({}{}, {} triangles): {} [{}]", inst.materialName,
                    l ? "set " : "no set", l ? l->name : std::string{}, inst.geometry.indexCount / 3, status,
                    LooseDescribe(inst.albedo));
            }
        }
        const Geometry& geometry = inst.geometry;
        D3D12_RAYTRACING_INSTANCE_DESC desc{};
        for (int r = 0; r < 3; r++)
            for (int c = 0; c < 4; c++)
                desc.Transform[r][c] = inst.localToWorld.m[c][r];   // row-vector matrix -> 3x4 column form
        const MaterialOverride* ov = MaterialOverrides::Find(inst.materialHash);
        bool masked = inst.masked;
        bool translucent = inst.translucent;
        if (ov)
        {
            if (ov->alphaMode == 1) { masked = true; translucent = false; }
            else if (ov->alphaMode == 2) { masked = false; translucent = false; }
        }

        auto color = TextureSlots(inst.albedo);
        // A loose PBR set (pt_loose_assets.cpp): its base colour in place of the game's, unless the game's alpha cuts or
        // blends it and the set's has none
        const LooseMaterial* loose = translucent ? nullptr : LooseFor(inst);
        const bool decalLike = masked || (inst.decal && !translucent);
        if (loose && loose->albedo != NoTexture && (loose->fromMesh || !decalLike || loose->albedoAlpha))
        {
            color.color = loose->albedo;
            color.decodeSrgb = loose->albedoDecodeSrgb;
        }
        desc.InstanceID = index;
        // 3-bit ray mask:
        //   Bit 0 (0x01) = opaque/masked geometry (hit by primary 0x05, bounce/transmission 0x01, reflection 0x05)
        //   Bit 1 (0x02) = shadow-casting opaque/masked geometry (hit by shadow rays 0x02)
        //   Bit 2 (0x04) = translucent water/glass/bottles (hit by primary 0x05, reflection 0x05, & F8 picker;
        //                  skipped by shadow rays 0x02 and transmission rays 0x01 so light/refractions pass through!)
        //   Bits 3, 4 (0x08, 0x10) = bits 0 and 2 of geometry the game did not draw this frame (not hit by primary rays)
        // A glowing surface casts no shadow: a lamp's light sits inside its bulb or tube. A dim unlit one (a far building
        // the game draws unlit) is no lamp.
        const bool isEmissiveMesh = Glowing(inst);
        const bool decal = inst.decal && !translucent;
        if (!translucent && (inst.albedo || masked || decal) && color.color == NoTexture)
            desc.InstanceMask = 0;
        else if (translucent)
            desc.InstanceMask = 0x04;
        else if (decal)
            desc.InstanceMask = 0x01;   // visible to camera, GI and reflections; never casts shadows
        else
            desc.InstanceMask = isEmissiveMesh ? 0x01 : 0x03;
        // A glow alone (a glow card, a light beam, a particle, Sam's goggles' lights) only lights (emissive lighting): no
        // ray meets it
        if (inst.glowOnly)
            desc.InstanceMask = 0;
        // Glass and water from the latest survey that the game has drawn before stay visible to the camera: the game's own
        // capture of them lags a frame, so a pane coming back into view would be missing for one (EvictGoneInstances drops
        // the ones it stops drawing). Never drawn, they stay hidden like the walls they are on: the game culls those
        // (zones, portals), and a pane or a dirt layer on glass would hang in the air without them.
        const bool surveyedGlass = translucent && inst.lastSeenFrame != 0 && inst.surveyFrame != 0 && inst.surveyFrame == lastSurveyFrame;
        if (!drawn && !surveyedGlass)
        {
            desc.InstanceMask = (desc.InstanceMask & 0x02) | ((desc.InstanceMask & 0x01) << 3) | ((desc.InstanceMask & 0x04) << 2);
            // Diagnostics: PT_DIAG_NOUNDRAWN=1 leaves what the game did not draw out of the bounce and reflection rays
            // (its shadows stay)
            static const bool noUndrawn = [] { char b[4]{}; return GetEnvironmentVariableA("PT_DIAG_NOUNDRAWN", b, sizeof(b)) > 0 && b[0] == '1'; }();
            if (noUndrawn)
                desc.InstanceMask &= ~0x18u;
        }
        // 0x20: the sky zone, which only rays that leave the world look for (pt_shared.hlsli SkyRay); 0x40 its dome, which
        // the physical sky replaces
        if (inst.sky)
            desc.InstanceMask = desc.InstanceMask ? (inst.skyDome ? 0x40 : 0x20) : 0;
        if (layer.under || elsewhere)
            desc.InstanceMask = 0;
        desc.Flags = D3D12_RAYTRACING_INSTANCE_FLAG_TRIANGLE_CULL_DISABLE |
            ((masked || decal) ? D3D12_RAYTRACING_INSTANCE_FLAG_FORCE_NON_OPAQUE : D3D12_RAYTRACING_INSTANCE_FLAG_FORCE_OPAQUE);
        desc.AccelerationStructure = relief && !vgPlace ? relief->blas : geometry.blas;
        if (relief && !vgPlace && desc.InstanceMask != 0)
            ++boxReliefs;
        // Its flat mesh as a marker of the surface the game drew there (below), for virtual geometry too: with what it
        // masked before its sections take its place
        const bool flatMarker = relief && desc.InstanceMask != 0 && standIns < MaxReliefStandIns &&
            !(vgPlace && (VirtualGeometryProbe() & 2u));   // probe: virtual geometry's markers left out
        // Virtual geometry: its sections in its stead, after the stand-ins, with its record (VgResolve)
        if (vgPlace && desc.InstanceMask != 0)
        {
            for (uint32_t i = 0; i < vgPlace->sections.size(); ++i)
            {
                const VgSection& s = vgPlace->sections[i];
                VgDraw draw{ desc, s.VertexBytes(), s.IndexWords(), s.IndexWords() + s.triangles * 3, inst.instanceKey, i };
                draw.desc.AccelerationStructure = s.blas;
                vgDraws.push_back(draw);
            }
            desc.InstanceMask = 0;
            if (drawn)
                reliefKeys.insert(inst.instanceKey);
        }
        memcpy(instanceDescs[Slot()].mapped + static_cast<size_t>(index) * sizeof(desc), &desc, sizeof(desc));
        // Its flat mesh, for the rays that look at triangles only (pt_shared.hlsli VisibleFlat, TraceTrianglesRange). Of
        // virtual geometry, only a marker of where the game drew that surface, which no ray meets as a surface: for the
        // camera ray that went past it, which the composite's depth would hide behind it (pt_primary.hlsl ReliefPassed);
        // its hit group index 1 (unused by inline rays) keeps it out of ReliefCrossing
        if (flatMarker)
        {
            desc.InstanceMask = 0x80;
            desc.AccelerationStructure = geometry.blas;
            desc.InstanceContributionToHitGroupIndex = vgPlace ? 1u : 0u;
            // Apart (VirtualGeometryOwnMarkers): every marker in their own structure, ReliefPassed's; of them only those of
            // relief in its boxes in the scene's too, for ReliefCrossing
            if (markersApart && markerCount < MaxReliefStandIns)
                memcpy(markerDescs[Slot()].mapped + static_cast<size_t>(markerCount++) * sizeof(desc), &desc, sizeof(desc));
            if (!markersApart || !vgPlace)
                memcpy(instanceDescs[Slot()].mapped + static_cast<size_t>(count + standIns++) * sizeof(desc), &desc, sizeof(desc));
            if (drawn)
                reliefKeys.insert(inst.instanceKey);
        }

        float envRefl = std::clamp(inst.envReflectivity, 0.f, 1.f);
        float roughOv = -1.0f;
        float metalOv = -1.0f;
        // Glass: its normal map as the game's environment pass reads it (texture * 2 - 1, unscaled)
        float normalStrength = translucent && (inst.wetness < 0.95f || inst.layerGroup != 0) ? 1.0f : 1.35f;
        // A puddle's two environment passes (pt_capture.cpp GlassPass): the material's, nearly flat, and the ripples'. Each
        // adds its cubemap, so one mirror ray stands for both: twice as strong, about the normal halfway between theirs
        // (L(a) + L(b) ~ 2 L((a + b) / 2) where the reflection changes smoothly)
        Float3 envColour = inst.specularColor;
        if (translucent && (inst.environmentPasses & 2u))
        {
            normalStrength = 1.0f;
            if (inst.environmentPasses == 3u)
            {
                normalStrength = 0.5f;
                envColour = { envColour.x * 2.0f, envColour.y * 2.0f, envColour.z * 2.0f };
            }
        }
        float heightScale = inst.heightScale;
        float emissiveAdd = 0.0f;
        uint32_t matType = inst.materialType;
        if (ov)
        {
            if (ov->reflectMode == 1) { envRefl = std::max(envRefl, 0.72f); roughOv = 0.08f; matType = 2; }
            else if (ov->reflectMode == 2) { envRefl = 1.0f; roughOv = 0.015f; metalOv = 0.95f; matType = 2; }
            else if (ov->reflectMode == 3) { envRefl = 0.0f; roughOv = 0.85f; metalOv = 0.0f; matType = 0; }
            if (ov->envReflectivity >= 0.0f) envRefl = std::clamp(ov->envReflectivity, 0.0f, 1.0f);
            if (ov->roughness >= 0.0f) roughOv = std::clamp(ov->roughness, 0.01f, 1.0f);
            if (ov->metallic >= 0.0f) metalOv = std::clamp(ov->metallic, 0.0f, 1.0f);
            normalStrength = std::clamp(ov->normalStrength, 0.0f, 2.5f);
            if (ov->heightScale >= 0.0f) heightScale = std::clamp(ov->heightScale, 0.0f, 0.12f);
            emissiveAdd = std::max(ov->emissiveBoost, 0.0f);
        }

        // The loose set's other maps. Its normal and height map lie over the uvs as its base colour does. The game's
        // specular stays as it is: where its mask and exponent come from the game's normal map's alpha, that map moves to
        // the specular slot (pt_primary.hlsl reads its alpha there for a loose instance)
        auto normalSlots = TextureSlots(inst.normalMap);
        const uint32_t gameNormalSlot = normalSlots.data;
        uint32_t heightSlot = TextureSlots(inst.heightMap).data;
        Float4 normalRowU = inst.normalUvRowU, normalRowV = inst.normalUvRowV;
        Float4 uvRowU = inst.uvRowU, uvRowV = inst.uvRowV;
        bool normalFromPosition = inst.normalUvFromPosition;
        float specularMaskScale = inst.specularMaskScale, specularExponent = inst.specularExponent;
        float specularExponentScale = inst.specularExponentScale;
        uint32_t specularTexture = TextureSlots(inst.specularMap).data;
        uint32_t pbrTextures = 0xFFFFFFFFu;
        bool looseHeight = false;
        if (geometry.looseMesh)
        {
            // Its own uvs, which none of the game's maps fit
            uvRowU = normalRowU = { 1, 0, 0, 0 };
            uvRowV = normalRowV = { 0, 1, 0, 0 };
            normalFromPosition = false;
            normalSlots = {};
            heightSlot = NoTexture;
            if (inst.specularChannel == 3)
                specularMaskScale = 0;
            else
                specularTexture = NoTexture;
            specularExponent += 0.5f * specularExponentScale;
            specularExponentScale = 0;
        }
        if (loose)
        {
            if (loose->normal != NoTexture)
            {
                normalSlots.data = loose->normal;
                normalSlots.signedNormal = loose->normalSigned;
                normalSlots.twoChannelNormal = loose->normalTwoChannel;
                normalRowU = uvRowU;
                normalRowV = uvRowV;
                normalFromPosition = false;
                heightSlot = NoTexture;   // the game's height map goes with the game's normal map
                if (loose->normalStrength >= 0)
                    normalStrength = std::clamp(loose->normalStrength, 0.0f, 2.5f);
            }
            // The set's height map only where the surface has no normal map at all: then a bump from it at its own slope
            // (INST_FLAG_LOOSE_HEIGHT). Its normal map carries that detail already, so with one the height goes only to
            // the traced relief (LooseRelief, ReliefMapsOf): no bump, parallax or darkening from it on top.
            looseHeight = loose->height != NoTexture && loose->normal == NoTexture && !inst.normalMap;
            if (looseHeight)
            {
                heightSlot = loose->height;
                heightScale = loose->heightScale >= 0 ? std::min(loose->heightScale, 0.12f)
                    : ov && ov->heightScale >= 0.0f ? heightScale : LooseHeightScale();
            }
            if (loose->roughness != NoTexture || loose->metalness != NoTexture)
                pbrTextures = (loose->roughness != NoTexture ? loose->roughness : NoSlot16) |
                    ((loose->metalness != NoTexture ? loose->metalness : NoSlot16) << 16);
            // A glTF material's factors where it has no map for them
            if (loose->roughnessFactor >= 0 && roughOv < 0)
                roughOv = std::clamp(loose->roughnessFactor, 0.01f, 1.0f);
            if (loose->metallicFactor >= 0 && metalOv < 0)
                metalOv = std::clamp(loose->metallicFactor, 0.0f, 1.0f);
        }
        // A loose set on a game mesh: the game's normal map's alpha (its specular mask with specularChannel 3, its
        // exponent) is read from the specular slot (pt_primary.hlsl), as the set's normal map has none of it
        if (loose && !geometry.looseMesh)
        {
            if (inst.specularChannel == 3)
            {
                if (gameNormalSlot != NoTexture)
                    specularTexture = gameNormalSlot;   // mask and exponent read from its alpha, as without the set
                else
                    specularExponentScale = 0;          // as the game's material without its normal map
            }
            else if (loose->normal != NoTexture)
            {
                // The exponent from the game's normal map's alpha, which the set's normal map takes the place of: its mean
                if (gameNormalSlot != NoTexture)
                    specularExponent += 0.5f * specularExponentScale;
                specularExponentScale = 0;
            }
        }
        const bool looseApplied = loose || geometry.looseMesh;
        // The PBR variant of the SCX material (INST_FLAG_PBR, LooseShading = pbr), or the game's lighting with the set's
        // maps (LooseShading = game). The debug overrides fix every loose surface's roughness or metalness.
        const LooseShadingMode shading = looseApplied ? LooseShading() : LooseShadingMode{};
        const bool pbr = looseApplied && shading.pbr;
        if (looseApplied && shading.debugRoughness >= 0.0f)
            roughOv = std::max(shading.debugRoughness, 0.01f);
        if (looseApplied && shading.debugMetallic >= 0.0f)
            metalOv = shading.debugMetallic;

        InstanceRecord record{};
        record.receiverMask = inst.receiverMask;
        record.vertexBase = geometry.vertexBase;
        record.indexBase = geometry.indexBase;
        record.texture = color.color;
        record.decodeSrgb = color.decodeSrgb;
        record.tint[0] = inst.tint.x; record.tint[1] = inst.tint.y; record.tint[2] = inst.tint.z; record.tint[3] = inst.tint.w;
        // Unlit: the colour its texture is multiplied by (INST_FLAG_UNLIT)
        record.emissive[0] = inst.unlit ? inst.unlitColour.x : inst.emissive.x + emissiveAdd;
        record.emissive[1] = inst.unlit ? inst.unlitColour.y : inst.emissive.y + emissiveAdd;
        record.emissive[2] = inst.unlit ? inst.unlitColour.z : inst.emissive.z + emissiveAdd;
        record.alphaRef = inst.alphaRef;
        record.specularStrength = std::clamp(inst.specularStrength, 0.f, 1.f);
        record.specularExponent = specularExponent;
        record.normalTexture = normalSlots.data;
        record.specularTexture = specularTexture;
        record.windowMap = !inst.facade ? NoTexture
            : WindowMapSlot(inst.specularChannel == 3 && inst.normalMap ? inst.normalMap : inst.specularMap);
        record.specularColor[0] = envColour.x;
        record.specularColor[1] = envColour.y;
        record.specularColor[2] = envColour.z;
        record.specularMaskScale = specularMaskScale;
        record.specularExponentScale = specularExponentScale;
        record.emissiveTexture = geometry.looseMesh ? NoTexture : TextureSlots(inst.emissiveMap).data;
        record.emissiveMaskScale = inst.emissiveMaskScale;
        record.envReflectivity = envRefl;
        record.wetness = std::clamp(inst.wetness, 0.f, 1.f);
        record.specularChannel = inst.specularChannel;
        record.materialType = matType;
        record.heightTexture = heightSlot;
        record.heightScale = heightScale;
        const bool isWater = translucent && inst.wetness >= 0.95f;
        // Glass lit as the game's base pass lights it (INST_FLAG_GAME_AMBIENT: its ambient and four lights), never in the
        // emissive lighting, which has none of the game's lights (pt_bounce.hlsli GlassLayerLights)
        const bool gameGlassLights = inst.glassLighting != GlassLighting::Unknown && !Lights::EmissiveLighting();
        record.flags = (normalSlots.signedNormal ? 1u : 0u) | (normalSlots.twoChannelNormal ? 2u : 0u) |
            (translucent ? 4u : 0u) | (isWater ? 8u : 0u) | (decal ? 16u : 0u) | (inst.mirror ? 32u : 0u) | (inst.sky ? 64u : 0u) |
            (inst.vertexColour ? 128u : 0u) | (gameGlassLights ? 256u : 0u) |
            (inst.glassLighting == GlassLighting::GameUnlit ? 512u : 0u) | (inst.translucent && inst.layerGroup != 0 ? 1024u : 0u) |
            (inst.facade && !translucent ? 2048u : 0u) | (inst.unlit && !translucent ? 4096u : 0u) | (inst.skyDome ? 16384u : 0u) |
            (inst.skyGlow ? 32768u : 0u) | (inst.skyFog ? 65536u : 0u) | (relief ? 131072u : 0u) |
            (normalFromPosition ? 524288u : 0u) | (looseApplied ? InstLooseFlag : 0u) | (looseHeight ? InstLooseHeightFlag : 0u) |
            (geometry.looseMesh ? InstLooseMeshFlag : 0u) | (pbr ? InstPbrFlag : 0u) |
            (pbr && shading.gameAmbient ? InstPbrGameAmbientFlag : 0u) |
            (pbr && shading.lightLists ? InstPbrLightListsFlag : 0u) | (pbr && shading.gameResponse ? InstPbrGameResponseFlag : 0u) |
            (inst.twoSided && !translucent && !decal && !inst.mirror && !inst.sky ? InstTwoSidedFlag : 0u) |
            (isWater && inst.deepWater ? InstDeepWaterFlag : 0u) | (isWater && inst.deepWater && Water::On() ? InstOwnWaterFlag : 0u);
        record.pbrTextures = pbrTextures;
        record.glowColour[0] = inst.glow ? inst.glowColour.x : 0.0f;
        record.glowColour[1] = inst.glow ? inst.glowColour.y : 0.0f;
        record.glowColour[2] = inst.glow ? inst.glowColour.z : 0.0f;
        const MaterialTextureSlots glowSlots = inst.glow ? TextureSlots(inst.glowTexture ? inst.glowTexture : inst.albedo)
                                                        : MaterialTextureSlots{};
        record.glowTexture = glowSlots.color;
        record.glowTriangle = index < emitFirstTriangle.size() ? emitFirstTriangle[index] : NoEmitter;
        if (inst.glow)
            record.flags |= InstGlowFlag | (inst.glowSideFade ? InstGlowSideFadeFlag : 0u) |
                (glowSlots.decodeSrgb ? InstGlowSrgbFlag : 0u) | (inst.glowParticle && inst.vertexColour ? InstGlowParticleFlag : 0u);
        record.reliefTexture = relief ? relief->map.slot : NoTexture;
        record.reliefBlock = relief ? relief->Block() : 0;
        record.reliefPixels = DisplacementPixels();
        record.nextLayer = layer.next;
        record.glassAmbient[0] = inst.glassAmbient.x;
        record.glassAmbient[1] = inst.glassAmbient.y;
        record.glassAmbient[2] = inst.glassAmbient.z;
        static_assert(sizeof(GlassVertexLights) == sizeof(float) * 40);
        memcpy(record.glassLightPosition, &inst.glassLights, sizeof(GlassVertexLights));
        record.envFresnelBias = inst.envFresnel.y;
        record.uvRowU[0] = uvRowU.x; record.uvRowU[1] = uvRowU.y;
        record.uvRowU[2] = uvRowU.z; record.uvRowU[3] = uvRowU.w;
        record.uvRowV[0] = uvRowV.x; record.uvRowV[1] = uvRowV.y;
        record.uvRowV[2] = uvRowV.z; record.uvRowV[3] = uvRowV.w;
        record.normalUvRowU[0] = normalRowU.x; record.normalUvRowU[1] = normalRowU.y;
        record.normalUvRowU[2] = normalRowU.z; record.normalUvRowU[3] = normalRowU.w;
        record.normalUvRowV[0] = normalRowV.x; record.normalUvRowV[1] = normalRowV.y;
        record.normalUvRowV[2] = normalRowV.z; record.normalUvRowV[3] = normalRowV.w;
        record.roughnessOverride = roughOv;
        record.metallicOverride = metalOv;
        record.normalStrength = normalStrength;
        record.envFresnelScale = inst.envFresnel.x;
        for (int c = 0; c < 4; ++c)
        {
            record.prevObjRow0[c] = inst.prevLocalToWorld.m[c][0];
            record.prevObjRow1[c] = inst.prevLocalToWorld.m[c][1];
            record.prevObjRow2[c] = inst.prevLocalToWorld.m[c][2];
        }
        memcpy(records[Slot()].mapped + static_cast<size_t>(index) * sizeof(record), &record, sizeof(record));
    }

    // Lights attached to movable meshes. SCCT never moves a Light actor with the lamp it belongs to (a swinging lamp
    // hit by a thrown object moves, its light stays put). Lights based on a lamp actor already follow it (Lights.cpp);
    // every other local light is bound once, while at rest, to the nearest movable mesh that plausibly carries it, and
    // from then on follows that mesh's transform.
    struct LightAttachment
    {
        uint64_t geometryKey = 0;    // 0: nothing found yet
        Float3   meshAnchor{};       // where the mesh was last seen
        Float3   restAnchor{};       // where the mesh was when the light was bound
        Float3   localPos{};         // light position in the mesh's object space
        Float3   localDir{};
        Float3   lastPos{};
        Float3   lastDir{};
        uint64_t nextSearch = 0;
    };
    std::unordered_map<uint64_t, LightAttachment> lightAttachments;
    std::vector<Light> frameLights;

    Float3 TransformPoint(const Float3& p, const Float4x4& m)
    {
        return { p.x * m.m[0][0] + p.y * m.m[1][0] + p.z * m.m[2][0] + m.m[3][0],
                 p.x * m.m[0][1] + p.y * m.m[1][1] + p.z * m.m[2][1] + m.m[3][1],
                 p.x * m.m[0][2] + p.y * m.m[1][2] + p.z * m.m[2][2] + m.m[3][2] };
    }

    Float3 TransformDir(const Float3& d, const Float4x4& m)
    {
        const Float3 r{ d.x * m.m[0][0] + d.y * m.m[1][0] + d.z * m.m[2][0],
                        d.x * m.m[0][1] + d.y * m.m[1][1] + d.z * m.m[2][1],
                        d.x * m.m[0][2] + d.y * m.m[1][2] + d.z * m.m[2][2] };
        const float len = std::sqrt(r.x * r.x + r.y * r.y + r.z * r.z);
        return len > 1e-6f ? Float3{ r.x / len, r.y / len, r.z / len } : d;
    }

    float DistSq(const Float3& a, const Float3& b)
    {
        const float x = a.x - b.x, y = a.y - b.y, z = a.z - b.z;
        return x * x + y * y + z * z;
    }

    // ---- The emissive lighting's lights (pt_emitters.hlsli): the glowing meshes the GPU cuts into emitters

    struct EmitLogged
    {
        uint32_t meshes = 0, triangles = 0, left = 0;
        std::chrono::steady_clock::time_point when{};
        bool     any = false;
    } emitLogged;

    // A world position's Morton code on a 64-unit lattice: meshes near each other near each other in the table
    uint64_t EmitMorton(const Float3& p)
    {
        const auto spread = [](float v)
        {
            uint64_t x = static_cast<uint64_t>(std::clamp(v / 64.0f + 1048576.0f, 0.0f, 2097151.0f)) & 0x1FFFFF;
            x = (x | x << 32) & 0x1F00000000FFFFull;
            x = (x | x << 16) & 0x1F0000FF0000FFull;
            x = (x | x << 8) & 0x100F00F00F00F00Full;
            x = (x | x << 4) & 0x10C30C30C30C30C3ull;
            x = (x | x << 2) & 0x1249249249249249ull;
            return x;
        };
        return spread(p.x) | spread(p.y) << 1 | spread(p.z) << 2;
    }

    // The glowing meshes among the frame's instances into the slot's table, those standing together together (the GPU's
    // clusters run over them when there are too many to cluster each alone), each instance's first triangle for
    // WriteInstance
    void PlanEmitters(uint32_t count, SceneBindings& out)
    {
        emitFirstTriangle.assign(count, NoEmitter);
        out.emitTable = 0;
        out.emitMeshes = out.emitTriangles = 0;
        if (!Lights::EmissiveLighting() || !emitTables[Slot()].mapped)
            return;
        struct Candidate
        {
            uint32_t record;
            uint64_t morton;
        };
        std::vector<Candidate> candidates;
        for (uint32_t i = 0; i < count; ++i)
        {
            const Instance& inst = *submittedInstances[i];
            if (inst.glow && !inst.sky && inst.geometry.blas && inst.geometry.indexCount >= 3)
                candidates.push_back({ i, EmitMorton(inst.worldAnchor) });
        }
        std::sort(candidates.begin(), candidates.end(), [](const Candidate& a, const Candidate& b)
            { return a.morton != b.morton ? a.morton < b.morton : a.record < b.record; });
        std::vector<EmitMesh> meshes;
        meshes.reserve(candidates.size());
        uint32_t triangles = 0, left = 0;
        for (const auto& c : candidates)
        {
            const Instance& inst = *submittedInstances[c.record];
            const uint32_t n = inst.geometry.indexCount / 3;
            if (meshes.size() == MaxEmitMeshes || triangles + n > MaxEmitTriangles)
            {
                ++left;
                continue;
            }
            EmitMesh m{ c.record, triangles, n, 0, {} };
            for (int r = 0; r < 3; ++r)
                for (int col = 0; col < 4; ++col)
                    m.rows[r][col] = inst.localToWorld.m[col][r];   // as WriteInstance's transform
            meshes.push_back(m);
            emitFirstTriangle[c.record] = triangles;
            triangles += n;
        }
        if (meshes.empty())
            return;
        memcpy(emitTables[Slot()].mapped, meshes.data(), meshes.size() * sizeof(EmitMesh));
        out.emitTable = emitTables[Slot()].Va();
        out.emitMeshes = static_cast<uint32_t>(meshes.size());
        out.emitTriangles = triangles;
        const bool changed = out.emitMeshes != emitLogged.meshes || triangles != emitLogged.triangles || left != emitLogged.left;
        const auto now = std::chrono::steady_clock::now();
        if (!emitLogged.any || (changed && now - emitLogged.when >= std::chrono::seconds(5)))
        {
            spdlog::info("PathTracing: emissive lighting: {} glowing meshes, {} triangles{}", out.emitMeshes, triangles,
                left ? fmt::format(" ({} more left out: past {} meshes or {} triangles)", left, MaxEmitMeshes, MaxEmitTriangles)
                     : std::string());
            emitLogged = { out.emitMeshes, triangles, left, now, true };
        }
    }

    void AttachLightsToMovers(const Frame& frame)
    {
        frameLights = frame.lights;
        if (UsesSensorMaterials(frame.camera.vision))
            return;

        struct Mover { const DrawPacket* draw; Float3 anchor; bool emissive; };
        std::vector<Mover> movers;
        for (const auto& d : frame.draws)
        {
            if (d.dynamic || d.palette || !Traced(d) || d.primitiveCount > 4000 || InWorldSpace(d.localToWorld))
                continue;
            const bool emissive = d.emissiveMap != nullptr || d.emissiveMaskScale > 0.01f ||
                (d.emissive.x + d.emissive.y + d.emissive.z) > 0.05f;
            movers.push_back({ &d, { d.localToWorld.m[3][0], d.localToWorld.m[3][1], d.localToWorld.m[3][2] }, emissive });
        }

        for (auto& light : frameLights)
        {
            if (light.kind == LightKind::Directional || light.followsActor)
                continue;
            const int32_t q[3]{ static_cast<int32_t>(std::lround(light.position.x)), static_cast<int32_t>(std::lround(light.position.y)),
                                static_cast<int32_t>(std::lround(light.position.z)) };
            uint64_t key = 14695981039346656037ull;
            for (int32_t v : q)
                key = (key ^ static_cast<uint32_t>(v)) * 1099511628211ull;
            auto& att = lightAttachments[key];

            if (att.geometryKey == 0)
            {
                if (frame.index < att.nextSearch)
                    continue;
                att.nextSearch = frame.index + 60;
                // A hanging lamp pivots at its hinge above the bulb and has a glowing bulb or shade. Only emissive
                // meshes qualify: weapons and gadgets carried by characters are rigid meshes too.
                const Mover* best = nullptr;
                float bestD2 = 150.0f * 150.0f;
                for (const auto& mv : movers)
                {
                    if (!mv.emissive || mv.anchor.z < light.position.z - 30.0f)
                        continue;
                    const float d2 = DistSq(mv.anchor, light.position);
                    if (d2 < bestD2)
                    {
                        bestD2 = d2;
                        best = &mv;
                    }
                }
                Float4x4 inv;
                if (!best || !InverseAffine(best->draw->localToWorld, inv))
                    continue;
                att.geometryKey = best->draw->geometryKey;
                att.meshAnchor = best->anchor;
                att.restAnchor = best->anchor;
                att.localPos = TransformPoint(light.position, inv);
                att.localDir = TransformDir(light.direction, inv);
                att.lastPos = light.position;
                att.lastDir = light.direction;
                continue;
            }

            const Mover* found = nullptr;
            float bestD2 = 300.0f * 300.0f;
            for (const auto& mv : movers)
            {
                if (mv.draw->geometryKey != att.geometryKey)
                    continue;
                const float d2 = DistSq(mv.anchor, att.meshAnchor);
                if (d2 < bestD2)
                {
                    bestD2 = d2;
                    found = &mv;
                }
            }
            if (found)
            {
                // A lamp swings around its hinge; anything travelling further was not the lamp. Let go of it.
                if (DistSq(found->anchor, att.restAnchor) > 120.0f * 120.0f)
                {
                    att = {};
                    att.nextSearch = UINT64_MAX;
                    continue;
                }
                att.meshAnchor = found->anchor;
                att.lastPos = TransformPoint(att.localPos, found->draw->localToWorld);
                att.lastDir = TransformDir(att.localDir, found->draw->localToWorld);
            }
            static const bool noAttach = [] { char b[8]{}; return GetEnvironmentVariableA("PT_DIAG_NOATTACH", b, sizeof(b)) > 0 && b[0] == '1'; }();
            static const bool lightDiag = [] { char b[4]{}; return GetEnvironmentVariableA("PT_DIAG", b, sizeof(b)) > 0 && b[0] == '1'; }();
            if (lightDiag && (DistSq(att.lastPos, light.position) > 1.0f || (light.kind == LightKind::Spot && DistSq(att.lastDir, light.direction) > 1e-4f)))
                spdlog::info("LIGHTDIAG f={} light {:.0f},{:.0f},{:.0f} r{:.0f} c{:.2f} -> {:.0f},{:.0f},{:.0f} found={} mesh {}@{:.0f},{:.0f},{:.0f}{}", frame.index,
                    light.position.x, light.position.y, light.position.z, light.radius, light.color.x + light.color.y + light.color.z,
                    att.lastPos.x, att.lastPos.y, att.lastPos.z, found != nullptr, found ? found->draw->materialName : std::string("-"),
                    att.meshAnchor.x, att.meshAnchor.y, att.meshAnchor.z, noAttach ? " (kept)" : "");
            if (noAttach)
                continue;
            light.position = att.lastPos;
            if (light.kind == LightKind::Spot)
                light.direction = att.lastDir;
        }
    }

    // Where the game has the light (a light that follows its lamp is placed where it was bound)
    Float3 PlacedPosition(const Light& light)
    {
        Float3 placed = light.position;
        if (light.followsActor)
        {
            const auto& m = light.toPlaced.m;
            const Float3 p = light.position;
            placed = { p.x * m[0][0] + p.y * m[1][0] + p.z * m[2][0] + m[3][0],
                       p.x * m[0][1] + p.y * m[1][1] + p.z * m[2][1] + m[3][1],
                       p.x * m[0][2] + p.y * m[1][2] + p.z * m[2][2] + m[3][2] };
        }
        return placed;
    }

    // The texture the game projects for a light, matched by where the game has the light
    const SpotCookie* FindCookie(const Frame& frame, const Light& light)
    {
        if (light.kind == LightKind::Directional || frame.cookies.empty())
            return nullptr;
        const Float3 placed = PlacedPosition(light);
        for (const auto& cookie : frame.cookies)
            if (DistSq(cookie.position, placed) < 4.0f)
                return &cookie;
        return nullptr;
    }

    void WriteCookie(LightRecord& r, const Frame& frame, const Light& light)
    {
        r.cookieTexture = NoTexture;
        const SpotCookie* cookie = FindCookie(frame, light);
        const auto slots = cookie ? TextureSlots(cookie->texture) : MaterialTextureSlots{};
        if (slots.data == NoTexture)
            return;
        r.cookieTexture = slots.data;
        Float4 rows[3]{ cookie->u, cookie->v, cookie->w };
        if (light.followsActor)
            for (auto& row : rows)
                row = Pullback(light.toPlaced, row);
        float* out[3]{ r.cookieU, r.cookieV, r.cookieW };
        for (int i = 0; i < 3; ++i)
        {
            out[i][0] = rows[i].x; out[i][1] = rows[i].y; out[i][2] = rows[i].z; out[i][3] = rows[i].w;
        }
    }

    uint32_t WriteLights(const Frame& frame)
    {
        if (frameLights.size() > MaxLights && !logged.lights)
        {
            spdlog::warn("PathTracing: {} lights this frame, only the first {} are traced", frameLights.size(), MaxLights);
            logged.lights = true;
        }

        const uint32_t count = static_cast<uint32_t>(std::min<size_t>(frameLights.size(), MaxLights));
        uint32_t cookies = 0;
        for (uint32_t i = 0; i < count; i++)
        {
            const Light& light = frameLights[i];
            Float3 dir = light.direction;
            const float len = std::sqrt(dir.x * dir.x + dir.y * dir.y + dir.z * dir.z);
            if (len > 0)
                dir = { dir.x / len, dir.y / len, dir.z / len };

            LightRecord r{};
            r.position[0] = light.position.x; r.position[1] = light.position.y; r.position[2] = light.position.z;
            r.radius = light.radius;
            r.specularRadius = light.specularRadius;
            r.specularColor[0] = light.specularColor.x;
            r.specularColor[1] = light.specularColor.y;
            r.specularColor[2] = light.specularColor.z;
            r.direction[0] = dir.x; r.direction[1] = dir.y; r.direction[2] = dir.z;
            r.cosInner = light.cosInner;
            r.color[0] = light.color.x; r.color[1] = light.color.y; r.color[2] = light.color.z;
            r.cosOuter = light.cosOuter;
            r.kind = static_cast<uint32_t>(light.kind);
            r.castShadows = light.castShadows ? 1 : 0;
            r.receiverMask = light.receiverMask;
            r.enableSpecular = light.enableSpecular ? 1 : 0;
            r.sourceRadius = light.sourceRadius > 0.f ? light.sourceRadius : 12.f;
            WriteCookie(r, frame, light);
            cookies += r.cookieTexture != NoTexture;
            memcpy(lightBuffers[Slot()].mapped + static_cast<size_t>(i) * sizeof(r), &r, sizeof(r));
        }
        if (!frame.cookies.empty() && !logged.cookies)
        {
            spdlog::info("PathTracing: {} projected spot light textures, {} of {} lights use one", frame.cookies.size(), cookies, count);
            logged.cookies = true;
        }
        return count;
    }

    float LightReach(const Light& light)
    {
        return std::max(light.radius, light.enableSpecular ? light.specularRadius : 0.f);
    }

    void WriteLightGrid(const Frame& frame, SceneBindings& out)
    {
        Float3 low{}, high{};
        bool haveLocalLight = false;
        for (uint32_t i = 0; i < out.lightCount; ++i)
        {
            const auto& light = frameLights[i];
            const float reach = LightReach(light);
            if (light.kind == LightKind::Directional || reach <= 0)
                continue;
            const auto p = light.position;
            const float pad = std::min(reach, 2500.f);
            const Float3 pMin{ p.x - pad, p.y - pad, p.z - pad };
            const Float3 pMax{ p.x + pad, p.y + pad, p.z + pad };
            if (!haveLocalLight)
            {
                low = pMin;
                high = pMax;
            }
            else
            {
                low = { std::min(low.x, pMin.x), std::min(low.y, pMin.y), std::min(low.z, pMin.z) };
                high = { std::max(high.x, pMax.x), std::max(high.y, pMax.y), std::max(high.z, pMax.z) };
            }
            haveLocalLight = true;
        }
        out.lightGridOrigin = low;
        const Float3 scale = { GridSide / std::max(1.f, high.x - low.x), GridSide / std::max(1.f, high.y - low.y),
                               GridSide / std::max(1.f, high.z - low.z) };
        out.lightGridScale = scale;
        for (auto& lights : cellLights)
            lights.clear();
        const auto cell = [](float p, float origin, float s)
        {
            return static_cast<uint32_t>(std::clamp((p - origin) * s, 0.f, static_cast<float>(GridSide - 1)));
        };
        for (uint32_t i = 0; i < out.lightCount; ++i)
        {
            const auto& light = frameLights[i];
            if (light.kind == LightKind::Directional)
            {
                for (auto& lights : cellLights)
                    lights.push_back(i);
                continue;
            }
            const auto p = light.position;
            const float r = LightReach(light);
            if (r <= 0)
                continue;
            const auto x0 = cell(p.x - r, low.x, scale.x), x1 = cell(p.x + r, low.x, scale.x);
            const auto y0 = cell(p.y - r, low.y, scale.y), y1 = cell(p.y + r, low.y, scale.y);
            const auto z0 = cell(p.z - r, low.z, scale.z), z1 = cell(p.z + r, low.z, scale.z);
            for (auto z = z0; z <= z1; ++z)
                for (auto y = y0; y <= y1; ++y)
                    for (auto x = x0; x <= x1; ++x)
                        cellLights[x + GridSide * (y + GridSide * z)].push_back(i);
        }

        auto* words = reinterpret_cast<uint32_t*>(lightGrids[Slot()].mapped);
        uint32_t offset = 2 * GridCells;
        uint32_t dropped = 0;
        for (uint32_t c = 0; c < GridCells; ++c)
        {
            const auto& lights = cellLights[c];
            const uint32_t avail = offset < MaxGridWords ? (MaxGridWords - offset) : 0;
            const uint32_t count = std::min<uint32_t>(static_cast<uint32_t>(lights.size()), avail);
            dropped += static_cast<uint32_t>(lights.size()) - count;
            words[2 * c] = offset;
            words[2 * c + 1] = count;
            if (count > 0)
                std::copy_n(lights.begin(), count, words + offset);
            offset += count;
        }
        if (dropped > 0 && !logged.lights)
        {
            spdlog::warn("PathTracing: spatial light grid truncated {} entries (used {}/{})", dropped, offset, MaxGridWords);
            logged.lights = true;
        }
        out.lightGrid = lightGrids[Slot()].Va();
    }

    D3D12_BUILD_RAYTRACING_ACCELERATION_STRUCTURE_INPUTS TlasInputs(uint32_t count)
    {
        D3D12_BUILD_RAYTRACING_ACCELERATION_STRUCTURE_INPUTS inputs{};
        inputs.Type = D3D12_RAYTRACING_ACCELERATION_STRUCTURE_TYPE_TOP_LEVEL;
        inputs.Flags = D3D12_RAYTRACING_ACCELERATION_STRUCTURE_BUILD_FLAG_PREFER_FAST_TRACE;
        inputs.NumDescs = count;
        inputs.DescsLayout = D3D12_ELEMENTS_LAYOUT_ARRAY;
        inputs.InstanceDescs = instanceDescs[Slot()].Va();
        return inputs;
    }

    // The frame's dynamic acceleration structures all fit: the slot's memory, which its fence has freed, grows to what
    // they need. Busier frames than any before grow it again.
    void ReserveDynamicBlas()
    {
        uint64_t need = dynamicBlasUsed;
        for (auto& entry : dynamics)
        {
            const auto desc = TriangleDesc(entry.geometry);
            const auto inputs = BlasInputs(&desc, true);
            Dev()->GetRaytracingAccelerationStructurePrebuildInfo(&inputs, &entry.prebuild);
            need += Align(entry.prebuild.ResultDataMaxSizeInBytes, D3D12_RAYTRACING_ACCELERATION_STRUCTURE_BYTE_ALIGNMENT);
        }
        Buffer& arena = dynamicBlas[Slot()];
        if (need <= arena.size)
            return;
        const uint64_t size = Align(need + need / 4, 1ull << 20);
        Release(arena);
        if (!CreateBuffer(arena, size, D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS, "dynamic BLAS",
                D3D12_RESOURCE_STATE_RAYTRACING_ACCELERATION_STRUCTURE))
            return;
        spdlog::info("PathTracing: dynamic acceleration structures of frame slot {} grown to {} MB for {} meshes", Slot(), size >> 20,
            dynamics.size());
    }

    void AddFrameDraws(List* list, Unwrapper& unwrapper, const Frame& frame)
    {
        const bool haveDynamics = dynamicFrame == frame.index;
        if (haveDynamics)
            ReserveDynamicBlas();
        curFramePoses.clear();
        curFramePoses.reserve(frame.draws.size());
        std::vector<SeenRigid> seenRigid;
        seenRigid.reserve(frame.draws.size());
        std::unordered_set<uint64_t> skyDrawn;   // the sky zone's meshes the game drew for this frame
        for (uint32_t i = 0; i < frame.draws.size(); i++)
        {
            const DrawPacket& draw = frame.draws[i];
            if (!Traced(draw))
                continue;

            if (draw.dynamic)
            {
                if (!haveDynamics)
                    continue;
                auto it = std::find_if(dynamics.begin(), dynamics.end(), [&](const DynamicEntry& e) { return e.drawIndex == i; });
                if (it != dynamics.end() && QueueBlas(it->geometry, true, &it->prebuild))
                {
                    auto inst = MakeInstance(draw, it->geometry, frame.index);
                    inst.prevLocalToWorld = FindPrevTransform(inst, true);
                    if (!inst.inWorldSpace)
                        curFramePoses.push_back({ inst.geometry.blas, inst.materialHash, inst.geometry.vertexCount, inst.worldAnchor, inst.localToWorld, true, false });
                    frameInstances.push_back(std::move(inst));
                }
                continue;
            }

            const GeoKey key{ draw.geometryKey, draw.revision };
            auto found = geometries.find(key);
            if (found == geometries.end())
            {
                Geometry g;
                // A loose replacement mesh for the StaticMeshActor's mesh standing there (pt_loose_assets.cpp): its part for
                // this section, or nothing where it has none; while it loads the section waits untraced
                LooseMeshUse use = LooseMeshUse::Original;
                LooseMeshPart part{};
                if (LooseMeshesOn() && !draw.sky && !draw.palette && frame.env.meshZones)
                    if (const std::string* mesh = frame.env.meshZones->MeshAt({ draw.localToWorld.m[3][0], draw.localToWorld.m[3][1],
                            draw.localToWorld.m[3][2] }))
                        use = LooseMeshFor(*mesh, draw.materialName, draw.geometryKey, part);
                if (use == LooseMeshUse::Wait)
                    continue;
                if (use == LooseMeshUse::Replace && part.vertices && part.indices && GatherLooseMesh(list, part, g))
                {
                    g.looseMaterial = part.material;
                    g.looseMesh = true;
                }
                else if (use != LooseMeshUse::Drop)
                    GatherStatic(list, unwrapper, draw, g);
                found = geometries.emplace(key, g).first;
            }
            if (found->second.blas == 0)
                continue;

            auto instance = MakeInstance(draw, found->second, frame.index);
            // The sky zone stands somewhere in the level, but is seen only through the sky: it is never remembered as world
            if (draw.sky || skyKeys.count(instance.instanceKey))
            {
                if (!draw.sky)
                    continue;
                skyKeys.insert(instance.instanceKey);
                if (const auto known = worldByKey.find(instance.instanceKey); known != worldByKey.end())
                {
                    worldInstances.erase(known->second);
                    worldByKey.erase(known);
                }
                if (Capture::LevelSky())
                {
                    levelSky.insert_or_assign(instance.instanceKey, instance);
                    skyDrawn.insert(instance.instanceKey);
                }
                frameInstances.push_back(std::move(instance));
                continue;
            }
            // Persist all static world and StaticMesh geometry across frames so offscreen/culled objects
            // continue casting shadows, bouncing GI, and appearing in reflections.
            if (!UsesSensorMaterials(frame.camera.vision))
            {
                const auto known = worldByKey.find(instance.instanceKey);
                const bool fresh = known == worldByKey.end();
                if (draw.surveyed)
                {
                    instance.surveyFrame = frame.index;
                    instance.lastSeenFrame = fresh ? 0 : known->second->lastSeenFrame;
                    // The survey cannot tell how the game lights glass (pt_capture.cpp): what its own view told stays
                    if (!fresh && instance.glassLighting == GlassLighting::Unknown)
                    {
                        instance.glassLighting = known->second->glassLighting;
                        instance.glassAmbient = known->second->glassAmbient;
                        instance.glassLights = known->second->glassLights;
                    }
                }
                else if (!fresh)
                    instance.surveyFrame = known->second->surveyFrame;
                if (!instance.inWorldSpace)
                {
                    if (fresh)
                        instance.prevLocalToWorld = FindPrevTransform(instance, false);
                    if (!draw.surveyed)
                        curFramePoses.push_back({ instance.geometry.blas, instance.materialHash, instance.geometry.vertexCount, instance.worldAnchor, instance.localToWorld, false, false });
                    if (fresh)
                        seenRigid.push_back({ instance.geometry.blas, instance.instanceKey, instance.worldAnchor });
                }
                RememberWorldInstance(instance);
            }
            else
            {
                frameInstances.push_back(std::move(instance));
            }
        }
        // The level's sky: its meshes the game did not draw for this frame, as it last drew them (where the sky zone is
        // drawn: the normal and night views)
        if (Capture::LevelSky() && (frame.camera.vision == VisionMode::Normal || frame.camera.vision == VisionMode::Night))
            for (const auto& [key, inst] : levelSky)
                if (!skyDrawn.contains(key))
                    frameInstances.push_back(inst);
        // Diagnostics (PT_DIAG=1): how many sky meshes the level's sky holds, as it changes (the survey's and the game's
        // own draws of one mesh are one)
        {
            static const bool diag = [] { char b[4]{}; return GetEnvironmentVariableA("PT_DIAG", b, sizeof(b)) > 0 && b[0] == '1'; }();
            static size_t logged = SIZE_MAX;
            if (diag && levelSky.size() != logged)
            {
                logged = levelSky.size();
                spdlog::info("LEVELSKYDIAG frame {}: the level's sky holds {} meshes, {} drawn by the game this frame", frame.index,
                    levelSky.size(), skyDrawn.size());
            }
        }
        if (!UsesSensorMaterials(frame.camera.vision))
        {
            // Only a frame that carries the survey's draws can tell what is gone
            const bool surveyed = frame.survey != lastSurvey && frame.survey != 0 &&
                std::any_of(frame.draws.begin(), frame.draws.end(), [](const DrawPacket& d) { return d.surveyed; });
            if (surveyed)
                lastSurveyFrame = frame.index;
            lastSurvey = frame.survey;
            EvictGoneInstances(frame, seenRigid, surveyed);
            if (surveyed)
                spdlog::info("PathTracing: the survey leaves {} static instances, {} of them out of the game's view",
                    worldInstances.size(),
                    std::count_if(worldInstances.begin(), worldInstances.end(), [&](const Instance& i) { return i.lastSeenFrame < frame.index; }));
        }
        prevFramePoses.swap(curFramePoses);
    }
}

bool pt::bk::SceneInit()
{
    const auto uav = D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS;
    // The relief region after the dynamic ones, and the stand-ins after the instances, only with
    // Graphics.PathTracingDisplacement
    const bool relief = DisplacementEnabled();
    // Virtual geometry's regions after those, its sections after the stand-ins and its table after the receivers
    const bool vgOn = VirtualGeometryEnabled();
    const uint32_t tlasEntries = MaxInstances + (relief ? MaxReliefStandIns : 0) + (vgOn ? MaxVgSections : 0);
    const uint64_t vertexBytes = vgOn ? VgVertexStart + static_cast<uint64_t>(VgVertexCapacity()) * VgVertexBytes
                                      : static_cast<uint64_t>(ReliefBase + (relief ? ReliefUnits : 0)) * VertexStride;
    const uint64_t indexWords = static_cast<uint64_t>(VgIndexStart) + (vgOn ? VgIndexCapacity() : 0);
    if (!CreateBuffer(vertexArena, vertexBytes, D3D12_HEAP_TYPE_DEFAULT, uav, "vertex arena") ||
        !CreateBuffer(indexArena, indexWords * 4, D3D12_HEAP_TYPE_DEFAULT, uav, "index arena") ||
        !CreateBuffer(scratch, ScratchSize, D3D12_HEAP_TYPE_DEFAULT, uav, "BLAS scratch", D3D12_RESOURCE_STATE_UNORDERED_ACCESS))
        return false;

    D3D12_RAYTRACING_ACCELERATION_STRUCTURE_PREBUILD_INFO info{};
    const auto inputs = TlasInputs(tlasEntries);
    Dev()->GetRaytracingAccelerationStructurePrebuildInfo(&inputs, &info);
    if (!CreateBuffer(tlas, info.ResultDataMaxSizeInBytes, D3D12_HEAP_TYPE_DEFAULT, uav, "TLAS",
            D3D12_RESOURCE_STATE_RAYTRACING_ACCELERATION_STRUCTURE) ||
        !CreateBuffer(tlasScratch, info.ScratchDataSizeInBytes, D3D12_HEAP_TYPE_DEFAULT, uav, "TLAS scratch",
            D3D12_RESOURCE_STATE_UNORDERED_ACCESS))
        return false;
    markersApart = relief && vgOn && VirtualGeometryOwnMarkers();
    if (markersApart)
    {
        D3D12_RAYTRACING_ACCELERATION_STRUCTURE_PREBUILD_INFO markerInfo{};
        const auto markerInputs = TlasInputs(MaxReliefStandIns);
        Dev()->GetRaytracingAccelerationStructurePrebuildInfo(&markerInputs, &markerInfo);
        if (!CreateBuffer(markerTlas, markerInfo.ResultDataMaxSizeInBytes, D3D12_HEAP_TYPE_DEFAULT, uav, "relief marker TLAS",
                D3D12_RESOURCE_STATE_RAYTRACING_ACCELERATION_STRUCTURE) ||
            !CreateBuffer(markerTlasScratch, markerInfo.ScratchDataSizeInBytes, D3D12_HEAP_TYPE_DEFAULT, uav, "relief marker TLAS scratch",
                D3D12_RESOURCE_STATE_UNORDERED_ACCESS))
            return false;
        for (uint32_t i = 0; i < FramesInFlight; i++)
            if (!CreateBuffer(markerDescs[i], MaxReliefStandIns * sizeof(D3D12_RAYTRACING_INSTANCE_DESC), D3D12_HEAP_TYPE_UPLOAD,
                    D3D12_RESOURCE_FLAG_NONE, "relief marker instance descs"))
                return false;
        spdlog::info("PathTracing: virtual geometry's flat markers in their own acceleration structure");
    }

    for (uint32_t i = 0; i < FramesInFlight; i++)
    {
        if (!CreateBuffer(dynamicBlas[i], DynamicBlasSize, D3D12_HEAP_TYPE_DEFAULT, uav, "dynamic BLAS",
                D3D12_RESOURCE_STATE_RAYTRACING_ACCELERATION_STRUCTURE) ||
            !CreateBuffer(instanceDescs[i], tlasEntries * sizeof(D3D12_RAYTRACING_INSTANCE_DESC), D3D12_HEAP_TYPE_UPLOAD,
                D3D12_RESOURCE_FLAG_NONE, "instance descs") ||
            !CreateBuffer(records[i], MaxInstances * sizeof(InstanceRecord), D3D12_HEAP_TYPE_UPLOAD, D3D12_RESOURCE_FLAG_NONE, "instance records") ||
            !CreateBuffer(lightBuffers[i], MaxLights * sizeof(LightRecord), D3D12_HEAP_TYPE_UPLOAD, D3D12_RESOURCE_FLAG_NONE, "lights") ||
            !CreateBuffer(lightGrids[i], (MaxGridWords + ReceiverWords + (vgOn ? VgTableWords : 0)) * sizeof(uint32_t), D3D12_HEAP_TYPE_UPLOAD,
                D3D12_RESOURCE_FLAG_NONE, "spatial light index") ||
            !CreateBuffer(emitTables[i], EmitTableBytes, D3D12_HEAP_TYPE_UPLOAD, D3D12_RESOURCE_FLAG_NONE, "glowing meshes"))
            return false;
    }
    if (relief)
    {
        if (!CreateBuffer(displaceScratch, DisplaceScratchBytes, D3D12_HEAP_TYPE_DEFAULT, uav, "relief scratch",
                D3D12_RESOURCE_STATE_UNORDERED_ACCESS) ||
            !CreateBuffer(reliefLinks, static_cast<uint64_t>(ReliefLinkEntries) * ReliefLinkBytes, D3D12_HEAP_TYPE_DEFAULT, uav,
                "relief links", D3D12_RESOURCE_STATE_UNORDERED_ACCESS))
            return false;
        reliefLinksClear = true;
        reliefRanges.Reset(ReliefUnits);
    }
    if (vgOn)
    {
        if (!CreateBuffer(vgData, VgDataBytes, D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_FLAG_NONE, "virtual geometry meshes",
                D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE))
            return false;
        spdlog::info("PathTracing: virtual geometry on: {} M diced triangles at most, {:.2f} pixels a triangle, smoothing {}, "
            "corners {}", VirtualGeometryTriangles() / 1000000, VirtualGeometryPixels(), VirtualGeometrySmooth() ? "on" : "off",
            VirtualGeometryCorners() ? "on" : "off");
    }
    VgReset();
    return true;
}

void pt::bk::SceneBeginSlot()
{
    paletteCursor = 0;
    uploadPage = 0;
    uploadUsed = 0;
    uploads.clear();
    dynamicVertexUsed = dynamicIndexUsed = 0;
    dynamicBlasUsed = 0;
    dynamicFrame = UINT64_MAX;
    dynamics.clear();
}

void pt::bk::SceneDynamicDraw(List* list, Unwrapper& unwrapper, const DrawPacket& draw, uint32_t drawIndex, uint64_t frameIndex)
{
    // A frame that was never composited leaves its gathers unused; the region is free again
    if (frameIndex != dynamicFrame)
    {
        dynamicVertexUsed = dynamicIndexUsed = 0;
        dynamics.clear();
        dynamicFrame = frameIndex;
    }

    std::erase_if(uploads, [](const BufferData& u) { return u.rewritten; });
    Counts counts;
    if (!CountDraw(draw, counts))
        return;

    if (dynamics.size() >= MaxDynamic || dynamicVertexUsed + counts.vertices > DynamicVertices ||
        dynamicIndexUsed + counts.triangles * 3 > DynamicIndices)
    {
        if (!logged.dynamics)
            spdlog::warn("PathTracing: dynamic geometry for this frame is full ({} draws, {} vertices), further dynamic draws are not traced",
                dynamics.size(), dynamicVertexUsed);
        logged.dynamics = true;
        return;
    }

    Geometry g{ StaticVertices + Slot() * DynamicVertices + dynamicVertexUsed, counts.vertices,
                StaticIndices + Slot() * DynamicIndices + dynamicIndexUsed, counts.triangles * 3, 0 };
    if (!RecordGather(list, unwrapper, draw, counts, g))
        return;

    dynamicVertexUsed += counts.vertices;
    dynamicIndexUsed += counts.triangles * 3;
    auto existing = std::find_if(dynamics.begin(), dynamics.end(), [&](const DynamicEntry& e) { return e.drawIndex == drawIndex; });
    if (existing != dynamics.end())
        existing->geometry = g;
    else
        dynamics.push_back({ drawIndex, g });
}

bool pt::bk::SceneBuild(List* list, Unwrapper& unwrapper, const Frame& frame, SceneBindings& out, IDirect3DDevice9* d3d9)
{
    std::erase_if(uploads, [](const BufferData& u) { return u.rewritten; });
    uint32_t budget = MaxTextureCopies;
    NextTextureFrame();
    // Loose PBR sets and meshes decoded since the last frame, onto the GPU (pt_loose_assets.cpp)
    LooseUpdate(list);
    for (const auto& draw : frame.draws)
        if (Traced(draw))
        {
            EnsureTexture(list, unwrapper, draw.albedo, budget);
            EnsureTexture(list, unwrapper, draw.specularMap, budget, true);
            EnsureTexture(list, unwrapper, draw.normalMap, budget, true, draw.normalMapRendered);
            EnsureTexture(list, unwrapper, draw.emissiveMap, budget, true);
            EnsureTexture(list, unwrapper, draw.heightMap, budget, true);
            if (draw.glow && draw.glowTexture != draw.albedo)
                EnsureTexture(list, unwrapper, draw.glowTexture, budget);
            if (IsFacade(draw))
            {
                const bool normalAlpha = draw.specularChannel == 3 && draw.normalMap;
                EnsureWindowMap(list, normalAlpha ? draw.normalMap : draw.specularMap, normalAlpha ? 3u : draw.specularChannel,
                    draw.materialName);
            }
        }
    // The game's shaders read the projected textures' stored values, without sRGB decoding
    for (const auto& cookie : frame.cookies)
        EnsureTexture(list, unwrapper, cookie.texture, budget, true);
    if (DisplacementEnabled())
        UpdateReliefMaps(list);

    frameInstances.clear();
    AddFrameDraws(list, unwrapper, frame);
    FollowActors(frame);
    UpdateRelief(list, frameInstances);
    FlushBuilds(list);
    submittedInstances.clear();
    std::vector<bool> drawn;
    for (const auto& inst : frameInstances)
    {
        if (submittedInstances.size() == MaxInstances)
            break;
        submittedInstances.push_back(&inst);
        drawn.push_back(true);
    }
    if (!UsesSensorMaterials(frame.camera.vision))
    {
        for (const auto& inst : worldInstances)
        {
            if (submittedInstances.size() == MaxInstances)
                break;
            submittedInstances.push_back(&inst);
            drawn.push_back(inst.lastSeenFrame >= frame.index);
        }
    }
    const auto layers = LinkGlassLayers();
    const auto count = static_cast<uint32_t>(submittedInstances.size());
    UpdateVirtualGeometry(list, frame);
    vgDraws.clear();

    // The level's stand-ins (low-detail models of what is near, which the game draws only from afar: the lighthouse
    // beach's SM_MOCKUP_Fort encloses the real fort) are traced only while the game draws them; every other remembered
    // mesh stays, in whatever zone, and casts its shadows
    const MeshZones* zones = frame.env.meshZones.get();
    uint32_t standIns = 0;
    reliefKeys.clear();
    boxReliefs = 0;
    markerCount = 0;
    // Where a mesh is traced as virtual geometry, no source mesh of it is traced (by any ray): the game's other draws of
    // it and its remembered copies (other keys, the same mesh where it stands) would stand flat over the relief, its
    // shadows and bounces
    std::unordered_map<uint64_t, uint32_t> vgSpots;
    if (VirtualGeometryEnabled())
        for (uint32_t i = 0; i < count; ++i)
        {
            const Instance& inst = *submittedInstances[i];
            if (ReliefFor(inst) && VgPlaceFor(inst))
                vgSpots.try_emplace(VgSpotKey(inst), i);
        }
    PlanEmitters(count, out);
    for (uint32_t i = 0; i < count; ++i)
    {
        const Instance& inst = *submittedInstances[i];
        bool standIn = !drawn[i] && zones && !inst.sky && !inst.inWorldSpace && zones->StandIn(inst.worldAnchor);
        if (!vgSpots.empty())
        {
            const auto spot = vgSpots.find(VgSpotKey(inst));
            standIn |= spot != vgSpots.end() && spot->second != i;
        }
        WriteInstance(i, inst, drawn[i], standIn, layers[i], count, standIns);
    }
    // Virtual geometry's sections after the stand-ins
    const auto vgCount = static_cast<uint32_t>(vgDraws.size());
    for (uint32_t i = 0; i < vgCount; ++i)
        memcpy(instanceDescs[Slot()].mapped + static_cast<size_t>(count + standIns + i) * sizeof(D3D12_RAYTRACING_INSTANCE_DESC),
            &vgDraws[i].desc, sizeof(D3D12_RAYTRACING_INSTANCE_DESC));
    const uint32_t reliefMarked = markersApart ? markerCount : standIns;
    if (DisplacementEnabled() && reliefMarked != reliefInstancesLogged && frame.index >= reliefLogFrame + 300)
    {
        reliefInstancesLogged = reliefMarked;
        reliefLogFrame = frame.index;
        spdlog::info("PathTracing: {} instances traced as relief, {} of them drawn this frame{}", reliefMarked, reliefKeys.size(),
            markersApart ? fmt::format(" ({} flat markers in the scene's acceleration structure)", standIns) : std::string());
    }
    out.skyGlow = false;
    out.ownWater = false;
    out.boxRelief = boxReliefs > 0;
    for (const Instance* inst : submittedInstances)
    {
        out.skyGlow = out.skyGlow || inst->skyGlow;
        out.ownWater = out.ownWater || (inst->deepWater && inst->translucent && inst->wetness >= 0.95f && Water::On());
    }

    // The rooms' surfaces: of each kind the textured material first by name, so the choice holds from frame to frame
    {
        const Instance* chosen[3]{};
        for (const Instance* inst : submittedInstances)
        {
            if (!inst->albedo || inst->translucent)
                continue;
            for (int k = 0; k < 3; ++k)
                if (inst->materialName.starts_with(RoomPrefixes[k]) && (!chosen[k] || inst->materialName < chosen[k]->materialName))
                    chosen[k] = inst;
        }
        out.roomTextures[3] = 0;
        std::string names;
        for (int k = 0; k < 3; ++k)
        {
            const auto slots = chosen[k] ? TextureSlots(chosen[k]->albedo) : MaterialTextureSlots{};
            out.roomTextures[k] = slots.color;
            out.roomTextures[3] |= slots.decodeSrgb ? 1u << k : 0u;
            names += (k ? ", " : "") + (chosen[k] ? chosen[k]->materialName : std::string("none"));
        }
        if (names != roomNames)
        {
            roomNames = names;
            spdlog::info("PathTracing: rooms behind windows: walls, floor, ceiling from {}", names);
        }
    }

    D3D12_BUILD_RAYTRACING_ACCELERATION_STRUCTURE_DESC desc{};
    desc.DestAccelerationStructureData = tlas.Va();
    desc.Inputs = TlasInputs(count + standIns + vgCount);
    desc.ScratchAccelerationStructureData = tlasScratch.Va();
    list->BuildRaytracingAccelerationStructure(&desc, 0, nullptr);
    if (markersApart)
    {
        D3D12_BUILD_RAYTRACING_ACCELERATION_STRUCTURE_DESC markerDesc{};
        markerDesc.DestAccelerationStructureData = markerTlas.Va();
        markerDesc.Inputs = TlasInputs(markerCount);
        markerDesc.Inputs.InstanceDescs = markerDescs[Slot()].Va();
        markerDesc.ScratchAccelerationStructureData = markerTlasScratch.Va();
        list->BuildRaytracingAccelerationStructure(&markerDesc, 0, nullptr);
    }
    UavBarrier(list);

    out.tlas = tlas.Va();
    out.markerTlas = markersApart ? markerTlas.Va() : tlas.Va();
    out.vertices = vertexArena.Va();
    out.indices = indexArena.Va();
    out.instances = records[Slot()].Va();
    out.lights = lightBuffers[Slot()].Va();
    AttachLightsToMovers(frame);
    // The emissive lighting: the glowing surfaces are the only lights, none of the level's placed lights is traced (nor
    // given to the game's receivers: SceneWriteReceivers finds none)
    out.emitLighting = Lights::EmissiveLighting();
    if (out.emitLighting)
        frameLights.clear();
    out.lightCount = WriteLights(frame);
    WriteLightGrid(frame, out);
    // The VG table (pt_shared.hlsli VgSection, VgResolve): the sections' first TLAS entry, then per section its vertices
    // (bytes), indices and parents (words)
    if (VirtualGeometryEnabled() && lightGrids[Slot()].mapped)
    {
        auto* words = reinterpret_cast<uint32_t*>(lightGrids[Slot()].mapped) + VgTableBase;
        words[0] = count + standIns;
        VgSeenTable table;
        table.frame = frame.index;
        table.entries.reserve(vgCount);
        for (uint32_t i = 0; i < vgCount; ++i)
            table.entries.push_back({ vgDraws[i].placeKey, vgDraws[i].section });
        vgSeenTables.push_back(std::move(table));
        while (vgSeenTables.size() > FramesInFlight + 2)
            vgSeenTables.pop_front();
        for (uint32_t i = 0; i < vgCount; ++i)
        {
            words[1 + i * 3] = vgDraws[i].vertexBytes;
            words[2 + i * 3] = vgDraws[i].indexWords;
            words[3 + i * 3] = vgDraws[i].parentWords;
        }
    }
    out.instanceCount = count;
    static const bool viewDiag = [] { char b[4]{}; return GetEnvironmentVariableA("PT_DIAG", b, sizeof(b)) > 0 && b[0] == '1'; }();
    if (viewDiag)
    {   // TEMP diagnostic: VIEWDIAG, what the traced scene holds per frame
        uint32_t sky = 0, skinned = 0, skinnedPolys = 0, frameOnly = 0, worldDrawn = 0, world = 0, translucent = 0;
        for (uint32_t i = 0; i < count; ++i)
        {
            const Instance* inst = submittedInstances[i];
            if (inst->sky)
                ++sky;
            else if (inst->receiverMask == CharacterReceiver)
            {
                ++skinned;
                skinnedPolys += inst->geometry.indexCount / 3;
            }
            else if (i < frameInstances.size())
                ++frameOnly;
            else
            {
                ++world;
                worldDrawn += drawn[i];
            }
            translucent += inst->translucent;
        }
        double colour = 0, reach = 0;
        uint32_t shadows = 0, cookies = 0, spots = 0;
        uint64_t hash = 1469598103934665603ull;
        for (uint32_t i = 0; i < out.lightCount; ++i)
        {
            const Light& l = frameLights[i];
            colour += l.color.x + l.color.y + l.color.z;
            reach += LightReach(l);
            shadows += l.castShadows;
            cookies += l.followsActor;
            spots += l.kind == LightKind::Spot;
            const float key[4]{ l.position.x, l.position.y, l.color.x + l.color.y + l.color.z, l.radius };
            for (float k : key)
                hash = (hash ^ std::bit_cast<uint32_t>(k)) * 1099511628211ull;
        }
        static std::unordered_set<uint64_t> lastDrawn;
        std::unordered_set<uint64_t> nowDrawn;
        std::string came, went;
        for (uint32_t i = frameInstances.size(); i < count; ++i)
            if (drawn[i])
            {
                const Instance* inst = submittedInstances[i];
                nowDrawn.insert(inst->instanceKey);
                if (!lastDrawn.contains(inst->instanceKey))
                    came += fmt::format("{}{}@{:.0f},{:.0f},{:.0f} ", inst->materialName, zones && zones->StandIn(inst->worldAnchor) ? "(standin)" : "",
                        inst->worldAnchor.x, inst->worldAnchor.y, inst->worldAnchor.z);
            }
        for (uint32_t i = frameInstances.size(); i < count; ++i)
            if (!drawn[i] && lastDrawn.contains(submittedInstances[i]->instanceKey))
                went += submittedInstances[i]->materialName + " ";
        lastDrawn.swap(nowDrawn);
        // MATDIAG: a remembered instance whose material values change from one frame to the next
        struct MatState
        {
            uint64_t material;
            float spec, maskScale, expScale, env, wet;
            const void* specMap;
            const void* normalMap;
            bool operator==(const MatState&) const = default;
        };
        static std::unordered_map<uint64_t, MatState> lastMat;
        std::string matChanges;
        for (uint32_t i = frameInstances.size(); i < count; ++i)
        {
            const Instance* inst = submittedInstances[i];
            const MatState now{ inst->materialHash, inst->specularStrength, inst->specularMaskScale, inst->specularExponentScale,
                inst->envReflectivity, inst->wetness, inst->specularMap, inst->normalMap };
            auto [it, added] = lastMat.try_emplace(inst->instanceKey, now);
            if (!added && !(it->second == now))
            {
                const MatState& was = it->second;
                matChanges += fmt::format("{}@{:.0f},{:.0f},{:.0f}{}: mat {:X}->{:X} spec {:.2f}->{:.2f} mask {:.2f}->{:.2f} env {:.2f}->{:.2f} "
                    "wet {:.2f}->{:.2f} specMap {}->{} normalMap {}->{}; ", inst->materialName, inst->worldAnchor.x, inst->worldAnchor.y,
                    inst->worldAnchor.z, drawn[i] ? "" : "(undrawn)", was.material, now.material, was.spec, now.spec, was.maskScale,
                    now.maskScale, was.env, now.env, was.wet, now.wet, was.specMap, now.specMap, was.normalMap, now.normalMap);
                it->second = now;
            }
        }
        if (!matChanges.empty())
            spdlog::info("MATDIAG f={} {}", frame.index, matChanges);
        if (!came.empty() || !went.empty())
            spdlog::info("DRAWDIAG f={} standIns={} came: {}| went: {}", frame.index, standIns, came, went);
        spdlog::info("VIEWDIAG f={} skyValid={} sky={} skinned={}/{}p frameOnly={} world={} drawn={} transl={} lights={} colour={:.3f} reach={:.0f} "
            "shadows={} cookies={} spots={} hash={:016X}", frame.index,
            frame.camera.sky.valid, sky, skinned, skinnedPolys, frameOnly, world, worldDrawn, translucent, out.lightCount, colour, reach, shadows,
            cookies, spots, hash);
    }

    // One summary a little after each level start, for checking what the capture delivers
    if (++buildsSinceClear == 120)
    {
        uint32_t dynamic = 0, textured = 0, masked = 0;
        for (const auto& d : frame.draws)
        {
            dynamic += d.dynamic;
            textured += d.albedo != nullptr;
            masked += d.blend == Blend::Masked;
        }
        const auto [seen, copied] = TextureCounts();
        const auto& p = frame.camera.position;
        spdlog::info("PathTracing: scene {} draws ({} dynamic, {} masked, {} with albedo), {} textures seen / {} copied, "
            "{} geometries, {} instances ({} persistent world meshes), {} lights; camera at {:.0f},{:.0f},{:.0f}",
            frame.draws.size(), dynamic, masked, textured, seen, copied, geometries.size(), count,
            worldInstances.size(), out.lightCount, p.x, p.y, p.z);
    }
    return true;
}

bool pt::bk::SceneWriteReceivers(const std::vector<Raster::ReceiverLight>* lights)
{
    if (!lights || !lightGrids[Slot()].mapped)
        return false;
    const uint32_t count = static_cast<uint32_t>(std::min<size_t>(frameLights.size(), MaxLights));
    std::vector<Float3> placed(count);
    for (uint32_t i = 0; i < count; ++i)
        placed[i] = PlacedPosition(frameLights[i]);

    // Entries grouped by receiver: count per id, then each id's first entry, then fill
    // A receiver lit by a light the tracer does not have (a character's grouped lights) keeps the light grid's lights
    std::vector<uint32_t> match(lights->size(), NoTexture), room(Raster::MaxReceivers, 0);
    std::vector<bool> unknown(Raster::MaxReceivers, false);
    uint32_t unmatched = 0;
    for (size_t e = 0; e < lights->size(); ++e)
    {
        const auto& light = (*lights)[e];
        const Float3 at{ light.position[0], light.position[1], light.position[2] };
        for (uint32_t i = 0; i < count && match[e] == NoTexture; ++i)
            if (DistSq(placed[i], at) < 4.0f)
                match[e] = i;
        if (light.receiver >= Raster::MaxReceivers)
            continue;
        if (match[e] != NoTexture)
            ++room[light.receiver];
        else if (std::max({ light.diffuse[0], light.diffuse[1], light.diffuse[2] }) > UnlitColour)
        {
            unknown[light.receiver] = true;
            ++unmatched;
        }
    }
    auto* words = reinterpret_cast<uint32_t*>(lightGrids[Slot()].mapped);
    uint32_t next = ReceiverBase + 2 * Raster::MaxReceivers;
    const uint32_t end = next + ReceiverEntryWords * MaxReceiverEntries;
    for (uint32_t id = 0; id < Raster::MaxReceivers; ++id)
    {
        room[id] = std::min(room[id], (end - next) / ReceiverEntryWords);
        words[ReceiverBase + 2 * id] = next;
        words[ReceiverBase + 2 * id + 1] = unknown[id] ? UnknownReceiver : 0;
        next += unknown[id] ? 0 : room[id] * ReceiverEntryWords;
    }
    for (size_t e = 0; e < lights->size(); ++e)
    {
        const auto& light = (*lights)[e];
        if (match[e] == NoTexture || light.receiver >= Raster::MaxReceivers || unknown[light.receiver])
            continue;
        uint32_t& filled = words[ReceiverBase + 2 * light.receiver + 1];
        if (filled == room[light.receiver])
            continue;
        uint32_t* entry = words + words[ReceiverBase + 2 * light.receiver] + filled * ReceiverEntryWords;
        entry[0] = match[e];
        std::memcpy(entry + 1, light.diffuse, sizeof(light.diffuse));
        std::memcpy(entry + 5, light.specular, sizeof(light.specular));
        std::memcpy(entry + 9, light.ramp, sizeof(light.ramp));
        ++filled;
    }
    if (unmatched != logged.unmatchedReceiverLights)
    {
        spdlog::debug("PathTracing: {} of {} lights the game lit objects with are not among the traced lights", unmatched, lights->size());
        logged.unmatchedReceiverLights = unmatched;
    }
    return true;
}

void pt::bk::SceneClear()
{
    for (auto& chunk : blasChunks)
        Release(chunk);
    blasChunks.clear();
    for (auto& pages : uploadPages)
    {
        for (auto& page : pages)
            Release(page);
        pages.clear();
    }
    uploadPage = 0;
    uploadUsed = 0;
    uploads.clear();
    blasChunkUsed = 0;
    geometries.clear();
    worldByKey.clear();
    worldInstances.clear();
    skyKeys.clear();
    levelSky.clear();
    lastSurvey = 0;
    lastSurveyFrame = 0;
    submittedInstances.clear();
    prevFramePoses.clear();
    curFramePoses.clear();
    lightAttachments.clear();
    frameLights.clear();
    dynamics.clear();
    pending.clear();
    staticVertexUsed = staticIndexUsed = 0;
    dynamicVertexUsed = dynamicIndexUsed = 0;
    VgReset();   // before the relief: its sections' acceleration structures lie in the relief's chunks
    reliefMeshes.clear();
    reliefKeys.clear();
    for (auto& chunk : reliefBlasChunks)
        Release(chunk);
    reliefBlasChunks.clear();
    reliefBlasRanges.clear();
    reliefBlasNew = {};
    reliefBlasBytes = 0;
    reliefDepth = -1.0f;
    reliefLinksClear = true;
    reliefStatusLogged.clear();
    reliefRanges.Reset(DisplacementEnabled() ? ReliefUnits : 0);
    reliefMeshesBuilt = 0;
    reliefTrianglesBuilt = 0;
    reliefInstancesLogged = 0;
    reliefLogFrame = 0;
    reliefFullLogged = false;
    noReliefLogged.clear();
    dynamicFrame = UINT64_MAX;
    logged = {};
    buildsSinceClear = 0;
    // The arenas are rewritten from offset 0 by the next gathers
    ResetTextureCache();
}

void pt::bk::VgSeen(const uint32_t* words, uint64_t frame)
{
    const auto table = std::find_if(vgSeenTables.begin(), vgSeenTables.end(), [&](const VgSeenTable& t) { return t.frame == frame; });
    if (table == vgSeenTables.end())
        return;
    const uint32_t stamp = static_cast<uint32_t>(frame + 1);
    const size_t n = std::min<size_t>(table->entries.size(), VgSeenWords);
    for (size_t i = 0; i < n; ++i)
    {
        if (words[i] != stamp)
            continue;
        auto place = vgPlaces.find(table->entries[i].first);
        if (place == vgPlaces.end())
        {
            // Moved since (VgFollowMoved): its key now, a few renames on at most
            uint64_t key = table->entries[i].first;
            for (int hop = 0; hop < 8 && place == vgPlaces.end(); ++hop)
            {
                const auto moved = vgMovedTo.find(key);
                if (moved == vgMovedTo.end())
                    break;
                key = moved->second.first;
                place = vgPlaces.find(key);
            }
        }
        if (place != vgPlaces.end() && table->entries[i].second < place->second.seen.size())
            place->second.seen[table->entries[i].second] = frame;
    }
}

bool pt::bk::VirtualGeometryPreparing(float& progress, std::string& status)
{
    // Relief meshes still being built, a readback or a bake under way, meshes to upload, sections in view to dice
    if (vgHold.load())
    {
        const uint32_t total = vgHoldTotal.load();
        progress = 0.5f * (total ? static_cast<float>(vgHoldDone.load()) / static_cast<float>(total) : 0.0f);
        status = "Building detailed geometry";
        return true;
    }
    if (vgBatch || vgReadback.resource || !vgUploads.empty() || vgLastFrame < vgQuietSince + VgQuietFrames)
    {
        progress = vgBatch || !vgUploads.empty() ? 0.5f : 0.0f;
        status = vgBatch || !vgUploads.empty() ? "Uploading detailed geometry" : "Reading the level's relief";
        return true;
    }
    if (vgInViewUnbuilt > 0 && vgUpdatedFrame + 2 >= vgLastFrame)
    {
        progress = 0.5f + 0.5f * (1.0f - static_cast<float>(vgInViewUnbuilt) / static_cast<float>(std::max(vgInViewFirst, 1u)));
        status = "Dicing the relief in view";
        return true;
    }
    progress = 1.0f;
    return false;
}

bool pt::bk::VirtualGeometryHolding(float& progress, std::string& status)
{
    if (!vgHold.load())
        return false;
    const uint32_t total = vgHoldTotal.load();
    progress = total ? static_cast<float>(vgHoldDone.load()) / static_cast<float>(total) : 0.0f;
    std::lock_guard lock(vgStatusMutex);
    status = vgHoldStatus;
    return true;
}

bool pt::Raster::HasRelief(uint64_t instanceKey)
{
    return instanceKey != 0 && reliefKeys.contains(instanceKey);
}

void pt::bk::ForgetTexture(void* texture)
{
    LooseForget(texture);   // a texture made at its address is another
    if (!EvictTexture(texture))
        return;
    worldInstances.remove_if([&](Instance& instance)
    {
        if (instance.albedo == texture)
        {
            worldByKey.erase(instance.instanceKey);
            return true;
        }
        if (instance.specularMap == texture)
            instance.specularMap = nullptr;
        if (instance.normalMap == texture)
            instance.normalMap = nullptr;
        if (instance.emissiveMap == texture)
            instance.emissiveMap = nullptr;
        if (instance.heightMap == texture)
            instance.heightMap = nullptr;
        if (instance.glowTexture == texture)
            instance.glowTexture = nullptr;
        return false;
    });
    // The level's sky the same way: a mesh whose colour is gone is dropped until the game draws it again
    std::erase_if(levelSky, [&](auto& entry)
    {
        Instance& instance = entry.second;
        if (instance.albedo == texture)
            return true;
        if (instance.specularMap == texture)
            instance.specularMap = nullptr;
        if (instance.normalMap == texture)
            instance.normalMap = nullptr;
        if (instance.emissiveMap == texture)
            instance.emissiveMap = nullptr;
        if (instance.heightMap == texture)
            instance.heightMap = nullptr;
        if (instance.glowTexture == texture)
            instance.glowTexture = nullptr;
        return false;
    });
}

bool pt::bk::SceneDescribeInstance(uint32_t instanceIndex, PickedSurface& out)
{
    if (instanceIndex >= submittedInstances.size() || !submittedInstances[instanceIndex])
        return false;
    const auto& inst = *submittedInstances[instanceIndex];
    out.materialHash = inst.materialHash;
    out.materialName = inst.materialName;
    out.hasNormal = inst.normalMap != nullptr;
    out.hasHeight = inst.heightMap != nullptr;
    out.hasSpecMask = inst.specularMap != nullptr || inst.specularMaskScale > 0.001f;
    out.hasCubemap = inst.envReflectivity > 0.01f;
    out.isMasked = inst.masked;
    out.liveHeightScale = inst.heightScale;
    if (const LooseMaterial* loose = LooseFor(inst))
    {
        out.looseSet = loose->name;
        out.looseMaps = { loose->albedo != NoTexture ? 'A' : '-', loose->normal != NoTexture ? 'N' : '-',
            loose->roughness != NoTexture ? 'R' : '-', loose->height != NoTexture ? 'H' : '-',
            loose->metalness != NoTexture ? 'M' : '-' };
    }
    out.valid = true;
    return true;
}
