#include "stdafx.h"
#include "pt_loose_assets.hpp"
#include "pt_loose_internal.hpp"
#include "pt_backend_internal.hpp"
#include "pt_level_settings.hpp"
#include "common.hpp"
#include "scct_globals.hpp"
#include "ue_reflect.hpp"

#include <array>
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <deque>
#include <thread>
#include <unordered_map>
#include <unordered_set>

// Loose assets for the path tracer (docs/LooseAssetLoader.md).
//
// Texture sets: a material's base texture is looked up by its Unreal name (Package.Group.Name, and its _HI twin) under
// the loose folder the first time the tracer sees its D3D9 texture (NoteBaseTexture). Worker threads find the set's files,
// decode them (DDS as stored, PNG through WIC with mips made here) and hand them to the frame's thread, which uploads
// them into textures of the tracer's own (bindless slots) a few a frame and lets the CPU copies go. WriteInstance
// (pt_backend_scene.cpp) puts the set's slots in the instance's record in place of the game's maps, and its normal and
// height map make the instance's relief (pt_relief_map.cpp, EnsureReliefMapFrom). Everything is let go with the texture
// cache (a new level, a device reset) and loaded again as the next level asks for it.
//
// Meshes: each StaticMeshActor's mesh is looked up the same way when the level starts (PrefetchMeshes) as .glb/.gltf;
// a mesh found replaces the original's geometry in the tracer's acceleration structures, a part per original section
// (pt_backend_scene.cpp AddFrameDraws), with its glTF materials as sets of their own.

namespace
{
    using namespace pt;
    using namespace pt::bk;
    using namespace pt::loose;

    constexpr uint32_t WorkerThreads      = 2;
    constexpr uint32_t MaxInFlight        = 3;              // sets being decoded or decoded and not yet uploaded
    constexpr uint64_t UploadBytesFrame   = 24ull << 20;    // per frame (at least one set)
    constexpr uint64_t MaxMeshCpuBytes    = 128ull << 20;   // replacement meshes kept on the CPU for the level
    constexpr int      MaxAliasDepth      = 4;

    // ---- Settings (EnhancedSCCT_PathTracing.ini: the map's section over [Default])

    struct Settings
    {
        bool     enabled = false;           // LooseAssets: auto (the folder exists), 1, 0
        bool     textures = false;          // LooseTextures
        bool     meshes = false;            // LooseMeshes
        bool     relief = true;             // LooseRelief
        std::filesystem::path root;         // LoosePath
        float    heightScale = 0.03f;       // LooseHeightScale
        float    reliefDepth = 0.003f;      // LooseReliefDepth: a set's relief depth where its .pbr.json gives none
        uint64_t budget = 2048ull << 20;    // LooseBudgetMB
        uint32_t maxSize = 1024;            // LooseMaxSize
        bool     normalOpenGl = false;      // LooseNormalConvention = opengl
        float    meshScale = 1.0f;          // LooseMeshScale
        bool     verbose = false;           // LooseLog
        bool     pbr = true;                // LooseShading = pbr (default) | game
        bool     pbrGameAmbient = false;    // LooseAmbient = zone (default) | game
        bool     pbrLightLists = true;      // LooseLightLists
        bool     pbrGameResponse = true;    // LooseLightResponse = game (default) | physical
        float    debugRoughness = -1.0f;    // LooseDebugRoughness: < 0 off, else every loose surface's roughness
        float    debugMetallic = -1.0f;     // LooseDebugMetallic
    };
    Settings settings;
    uint32_t settingsGeneration = 0;

    std::optional<bool> Switch(const char* key)
    {
        const auto text = LevelSettings::Key(key);
        if (!text)
            return std::nullopt;
        std::string v = *text;
        std::erase_if(v, [](char c) { return c == ' ' || c == '\t'; });
        for (auto& c : v)
            c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
        if (v == "1" || v == "true" || v == "on" || v == "yes")
            return true;
        if (v == "0" || v == "false" || v == "off" || v == "no")
            return false;
        return std::nullopt;   // auto, or anything else
    }

    std::filesystem::path GameDir()
    {
        return sExePath.parent_path();   // sExePath: the game's System folder
    }

    const Settings& Current()
    {
        if (settingsGeneration == LevelSettings::Generation())
            return settings;
        settingsGeneration = LevelSettings::Generation();
        Settings s;
        if (const auto path = LevelSettings::Key("LoosePath"); path && !path->empty())
        {
            std::filesystem::path p = std::filesystem::u8path(*path);
            s.root = p.is_absolute() ? p : GameDir() / p;
        }
        else
            s.root = GameDir() / "EnhancedSCCT" / "PBR";
        std::error_code ec;
        const bool exists = std::filesystem::is_directory(s.root, ec);
        s.enabled = Switch("LooseAssets").value_or(exists) && exists;
        s.textures = s.enabled && Switch("LooseTextures").value_or(true);
        s.meshes = s.enabled && Switch("LooseMeshes").value_or(false);
        s.relief = Switch("LooseRelief").value_or(true);
        if (const auto v = LevelSettings::Float("LooseHeightScale"))
            s.heightScale = std::clamp(*v, 0.0f, 0.12f);
        if (const auto v = LevelSettings::Float("LooseReliefDepth"); v && *v >= 0)
            s.reliefDepth = *v;
        if (const auto v = LevelSettings::Float("LooseBudgetMB"))
            s.budget = static_cast<uint64_t>(std::clamp(*v, 64.0f, 16384.0f)) << 20;
        if (const auto v = LevelSettings::Float("LooseMaxSize"))
            s.maxSize = std::clamp(static_cast<uint32_t>(*v), 64u, 4096u);
        if (const auto v = LevelSettings::Key("LooseNormalConvention"))
        {
            std::string c = *v;
            for (auto& ch : c)
                ch = static_cast<char>(std::tolower(static_cast<unsigned char>(ch)));
            s.normalOpenGl = c.find("opengl") != std::string::npos || c.find("up") != std::string::npos;
        }
        if (const auto v = LevelSettings::Float("LooseMeshScale"); v && *v > 0)
            s.meshScale = *v;
        s.verbose = Switch("LooseLog").value_or(false);
        const auto word = [](const char* key)
        {
            std::string v = LevelSettings::Key(key).value_or(std::string{});
            for (auto& c : v)
                c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
            return v;
        };
        s.pbr = word("LooseShading").find("game") == std::string::npos;
        s.pbrGameAmbient = word("LooseAmbient").find("game") != std::string::npos;
        // The tracer decides which lights reach a surface (the light grid's unless asked for the game's lists). Their
        // response stays the game's unless asked for the physical one: the level's lights were set for it, and Lambert in
        // linear light blows the lamps out (the game's bloom flares on them)
        s.pbrLightLists = Switch("LooseLightLists").value_or(false);
        s.pbrGameResponse = word("LooseLightResponse").find("phys") == std::string::npos;
        if (const auto v = LevelSettings::Float("LooseDebugRoughness"); v && *v >= 0)
            s.debugRoughness = std::clamp(*v, 0.0f, 1.0f);
        if (const auto v = LevelSettings::Float("LooseDebugMetallic"); v && *v >= 0)
            s.debugMetallic = std::clamp(*v, 0.0f, 1.0f);
        const bool changed = s.enabled != settings.enabled || s.textures != settings.textures || s.meshes != settings.meshes ||
            s.root != settings.root || s.budget != settings.budget || s.maxSize != settings.maxSize || s.pbr != settings.pbr ||
            s.pbrGameAmbient != settings.pbrGameAmbient || s.debugRoughness != settings.debugRoughness ||
            s.debugMetallic != settings.debugMetallic || s.pbrLightLists != settings.pbrLightLists ||
            s.pbrGameResponse != settings.pbrGameResponse;
        if (changed || settingsGeneration <= 2)
            spdlog::info("PathTracing: loose assets {} (textures {}, meshes {}, relief {}): {} {}; budget {} MB, maps up to {}, "
                "normal maps {}; shading {} (ambient {}, lights {}, diffuse response {}){}{}", s.enabled ? "on" : "off",
                s.textures ? "on" : "off", s.meshes ? "on" : "off", s.relief ? "on" : "off", s.root.string(),
                exists ? "found" : "not found", s.budget >> 20, s.maxSize,
                s.normalOpenGl ? "OpenGL (green flipped on load)" : "DirectX", s.pbr ? "PBR" : "the game's",
                s.pbrGameAmbient ? "the game's" : "the zone's", s.pbrLightLists ? "the object's lists" : "the grid's",
                s.pbrGameResponse ? "the game's" : "physical",
                s.debugRoughness >= 0 ? fmt::format(", debug roughness {:.2f}", s.debugRoughness) : std::string{},
                s.debugMetallic >= 0 ? fmt::format(", debug metallic {:.2f}", s.debugMetallic) : std::string{});
        settings = std::move(s);
        return settings;
    }

    // ---- Names

    std::string NameOf(int32_t index)
    {
        if (index <= 0 || index >= scct::FNameNames.ArrayNum)
            return {};
        const char* s = scct::NameAnsi(index);
        if (!s || !scct::IsReadable(s, 1))
            return {};
        constexpr uintptr_t PageSize = 0x1000;
        std::string out;
        for (int i = 0; i < 128 && s[i] != 0; ++i)
        {
            out.push_back(s[i]);
            if (((reinterpret_cast<uintptr_t>(s + i + 1)) & (PageSize - 1)) == 0 && !scct::IsReadable(s + i + 1, 1))
                break;
        }
        return out;
    }

    // Texture.LinkedHiResTexture: the high resolution twin the game swaps in (characters)
    const void* LinkedHiRes(const void* texture)
    {
        static int offset = -2;
        if (offset == -2)
        {
            if (!ue::Validate())
                return nullptr;
            const auto* cls = ue::FindClass("Engine.Texture");
            if (!cls)
                return nullptr;
            const auto prop = ue::FindProperty(cls, "LinkedHiResTexture", "ObjectProperty");
            offset = prop.offset >= 0 ? prop.offset : -1;
            spdlog::info("PathTracing: Texture.LinkedHiResTexture {}", offset >= 0 ? fmt::format("at +{:#x}", offset) : "not found");
        }
        if (offset < 0 || !texture)
            return nullptr;
        const auto* at = static_cast<const uint8_t*>(texture) + offset;
        if (!scct::IsReadable(at, sizeof(void*)))
            return nullptr;
        const void* linked = nullptr;
        std::memcpy(&linked, at, sizeof(linked));
        return linked;
    }

    bool EndsWithHi(const std::string& s)
    {
        return s.size() > 3 && (s.compare(s.size() - 3, 3, "_HI") == 0 || s.compare(s.size() - 3, 3, "_hi") == 0);
    }

    std::string Lower(std::string s)
    {
        for (auto& c : s)
            c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
        return s;
    }

    // Package.Group.Name -> <root>/Package/Group/Name
    std::filesystem::path BasePath(const std::filesystem::path& root, const std::string& name)
    {
        std::filesystem::path p = root;
        size_t begin = 0;
        for (;;)
        {
            const size_t dot = name.find('.', begin);
            p /= std::filesystem::u8path(name.substr(begin, dot == std::string::npos ? std::string::npos : dot - begin));
            if (dot == std::string::npos)
                break;
            begin = dot + 1;
        }
        return p;
    }

    bool FileExists(const std::filesystem::path& p)
    {
        const DWORD a = GetFileAttributesW(p.c_str());
        return a != INVALID_FILE_ATTRIBUTES && !(a & FILE_ATTRIBUTE_DIRECTORY);
    }

    std::filesystem::path WithSuffix(const std::filesystem::path& base, const char* suffix)
    {
        std::filesystem::path p = base;
        p += suffix;
        return p;
    }

    // ---- Work for the worker threads

    struct Job
    {
        uint32_t generation = 0;
        uint32_t id = 0;
        bool     mesh = false;
        std::vector<std::string> candidates;   // names to look under, in order
        Settings settings;
    };

    enum class Outcome : uint8_t { Missing, Failed, Found, Alias };

    struct Result
    {
        uint32_t generation = 0;
        uint32_t id = 0;
        bool     mesh = false;
        Outcome  outcome = Outcome::Missing;
        uint32_t aliasOf = 0;
        std::string found;                        // the name it was found under
        std::string why;                          // Failed
        std::filesystem::path base;
        std::array<Image, size_t(MapKind::Count)> images;
        std::array<std::filesystem::path, size_t(MapKind::Count)> files;
        float heightScale = -1.0f, normalStrength = -1.0f;
        float reliefDepth = -1.0f;          // .pbr.json relief_depth
        bool normalOpenGl = false;
        GltfMesh gltf;
        uint64_t Bytes() const
        {
            uint64_t b = gltf.cpuBytes;
            for (const auto& i : images)
                b += i.data.size();
            for (const auto& m : gltf.materials)
                b += m.albedo.data.size() + m.normal.data.size() + m.roughness.data.size() + m.metalness.data.size();
            return b;
        }
    };

    std::atomic<uint64_t> gpuBytes{ 0 };      // of the sets on the GPU now
    std::atomic<uint64_t> meshCpuBytes{ 0 };  // of the meshes kept on the CPU now

    class Pool
    {
    public:
        explicit Pool(uint32_t currentGeneration) : generation(currentGeneration) {}

        void Ask(Job&& job)
        {
            std::lock_guard lock(mutex);
            // The frame's side is the one that counts: a pool behind it (a reset it did not hear of) catches up, so its
            // jobs' results are not taken for an old level's
            if (job.generation > generation)
            {
                generation = job.generation;
                claimed.clear();
            }
            if (threads.empty())
                for (uint32_t i = 0; i < WorkerThreads; ++i)
                    threads.emplace_back([this] { Run(); }).detach();   // they wait for work to the process's end
            jobs.push_back(std::move(job));
            wake.notify_one();
        }

        std::vector<Result> Take(uint64_t byteBudget)
        {
            std::lock_guard lock(mutex);
            std::vector<Result> out;
            uint64_t bytes = 0;
            while (!done.empty() && (out.empty() || bytes + done.front().Bytes() <= byteBudget))
            {
                bytes += done.front().Bytes();
                out.push_back(std::move(done.front()));
                done.pop_front();
                --inFlight;
            }
            if (!out.empty())
                wake.notify_all();
            return out;
        }

        // Everything asked or done let go; what is decoding now is dropped when it is done (its generation is old)
        void Clear(uint32_t newGeneration)
        {
            std::lock_guard lock(mutex);
            generation = newGeneration;
            discarded += static_cast<uint32_t>(jobs.size() + done.size());
            jobs.clear();
            inFlight -= static_cast<uint32_t>(done.size());
            done.clear();
            claimed.clear();
            wake.notify_all();
        }

        // A set's files, claimed by the first set that finds them: a second name finding the same files (X and X_HI
        // both falling back to one set) shares the first's textures instead of loading them again
        uint32_t Claim(const std::string& key, uint32_t id, uint32_t jobGeneration)
        {
            std::lock_guard lock(mutex);
            if (jobGeneration != generation)
                return id;
            return claimed.try_emplace(key, id).first->second;
        }

    private:
        void Run()
        {
            EnsureCom();
            for (;;)
            {
                Job job;
                {
                    std::unique_lock lock(mutex);
                    wake.wait(lock, [this] { return !jobs.empty() && inFlight < MaxInFlight; });
                    job = std::move(jobs.front());
                    jobs.pop_front();
                    ++inFlight;
                }
                Result result = job.mesh ? LoadMesh(job) : LoadSet(job);
                std::lock_guard lock(mutex);
                if (job.generation != generation)
                {
                    ++droppedOld;
                    --inFlight;
                    wake.notify_all();
                    continue;
                }
                done.push_back(std::move(result));
            }
        }

        Result LoadSet(const Job& job);
        Result LoadMesh(const Job& job);

        std::mutex mutex;
        std::condition_variable wake;
        std::deque<Job> jobs;
        std::deque<Result> done;
        uint32_t inFlight = 0;
        uint32_t generation = 1;
        std::vector<std::thread> threads;
        std::unordered_map<std::string, uint32_t> claimed;

    public:
        // For the level's summary (LogSummary): results dropped as an old level's, jobs and results let go by a reset
        std::atomic<uint32_t> droppedOld{ 0 }, discarded{ 0 };

        size_t Waiting()
        {
            std::lock_guard lock(mutex);
            return jobs.size() + inFlight;   // inFlight counts the done ones too
        }
    };
    Pool* pool = nullptr;   // never destroyed: its threads wait for work to the process's end
    uint32_t generation = 1;   // bumped by every LooseReset, made or not the pool is

    Pool& Workers()
    {
        if (!pool)
            pool = new Pool(generation);
        return *pool;
    }

    // What the loader did this level, logged once a few seconds into it and again whenever its queue drains after more
    struct Stats
    {
        uint32_t noted = 0;        // base textures seen (NoteBaseTexture)
        uint32_t noName = 0;       // ... whose object name could not be read
        uint32_t knownName = 0;    // ... whose name already had a set
        uint32_t queued = 0;       // set jobs asked
        uint32_t meshQueued = 0;
        uint32_t found = 0, missing = 0, failed = 0, alias = 0;
        uint32_t meshFound = 0, meshMissing = 0, meshFailed = 0;
        uint32_t staleAccept = 0;  // results of an old level reaching Accept
    };
    Stats stats;
    std::chrono::steady_clock::time_point levelStart = std::chrono::steady_clock::now();
    bool summaryLogged = false;
    uint32_t summaryResolved = 0;   // found + missing + failed + alias (+ meshes) at the last summary

    std::string ReadText(const std::filesystem::path& file)
    {
        std::ifstream in(file, std::ios::binary);
        if (!in)
            return {};
        std::string text((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
        return text.size() > (1u << 20) ? std::string{} : text;
    }

    Result Pool::LoadSet(const Job& job)
    {
        Result r;
        r.generation = job.generation;
        r.id = job.id;
        const Settings& s = job.settings;
        for (const std::string& name : job.candidates)
        {
            const std::filesystem::path base = BasePath(s.root, name);
            const std::filesystem::path jsonFile = WithSuffix(base, ".pbr.json");
            Json json;
            bool haveJson = false;
            if (FileExists(jsonFile))
            {
                std::string error;
                haveJson = ParseJson(ReadText(jsonFile), json, error);
                if (!haveJson)
                    spdlog::warn("PathTracing: loose set {}: {} is not used: {}", name, jsonFile.string(), error);
            }
            // The maps the json lists, or all of them
            std::array<bool, size_t(MapKind::Count)> wanted{};
            wanted.fill(true);
            if (const Json* maps = haveJson ? json.Find("maps") : nullptr; maps && maps->type == Json::Type::Array && !maps->items.empty())
            {
                wanted.fill(false);
                for (const Json& m : maps->items)
                    for (size_t k = 0; k < wanted.size(); ++k)
                        if (m.type == Json::Type::String && Lower(m.string) == KindName(MapKind(k)))
                            wanted[k] = true;
            }
            bool any = false;
            for (size_t k = 0; k < r.files.size(); ++k)
            {
                r.files[k].clear();
                if (!wanted[k])
                    continue;
                // DDS first: it loads as stored
                for (const char* ext : { ".dds", ".png" })
                {
                    std::filesystem::path f = WithSuffix(base, MapSuffix[k]);
                    f += ext;
                    if (FileExists(f))
                    {
                        r.files[k] = f;
                        any = true;
                        break;
                    }
                }
            }
            if (!any)
                continue;

            r.found = name;
            r.base = base;
            const uint32_t owner = Claim(Lower(base.string()), job.id, job.generation);
            if (owner != job.id)
            {
                r.outcome = Outcome::Alias;
                r.aliasOf = owner;
                return r;
            }
            if (gpuBytes.load() >= s.budget)
            {
                r.outcome = Outcome::Failed;
                r.why = fmt::format("the budget of {} MB is used up (LooseBudgetMB)", s.budget >> 20);
                return r;
            }
            float roughnessScale = 1.0f, metalnessScale = 1.0f;
            r.normalOpenGl = s.normalOpenGl;
            if (haveJson)
            {
                if (const auto src = json.String("source"); src && Lower(*src) != Lower(name))
                    spdlog::info("PathTracing: loose set {}: its .pbr.json names {}", name, *src);
                if (const auto v = json.Number("height_scale"); v && *v >= 0)
                    r.heightScale = static_cast<float>(*v);
                if (const auto v = json.Number("relief_depth"); v && *v >= 0)
                    r.reliefDepth = static_cast<float>(*v);
                if (const auto v = json.Number("normal_strength"); v && *v >= 0)
                    r.normalStrength = static_cast<float>(*v);
                if (const auto v = json.Number("roughness_scale"); v && *v > 0)
                    roughnessScale = static_cast<float>(*v);
                if (const auto v = json.Number("metalness_scale"); v && *v > 0)
                    metalnessScale = static_cast<float>(*v);
                if (const auto v = json.String("normal_convention"))
                    r.normalOpenGl = Lower(*v).find("opengl") != std::string::npos;
            }
            bool loaded = false;
            for (size_t k = 0; k < r.files.size(); ++k)
            {
                if (r.files[k].empty())
                    continue;
                DecodeOptions o;
                o.kind = MapKind(k);
                o.maxSize = s.maxSize;
                o.flipGreen = o.kind == MapKind::Normal && r.normalOpenGl;
                o.scale = o.kind == MapKind::Roughness ? roughnessScale : o.kind == MapKind::Metalness ? metalnessScale : 1.0f;
                std::string error;
                if (!LoadMap(r.files[k], o, r.images[k], error))
                {
                    spdlog::warn("PathTracing: loose set {}: {} is not used: {}", name, r.files[k].string(), error);
                    r.images[k] = {};
                    r.files[k].clear();
                    continue;
                }
                if (o.kind != MapKind::Albedo && o.kind != MapKind::Normal && r.images[k].source.starts_with("dds") &&
                    o.scale != 1.0f)
                    r.images[k].source += ", its scale not applied (DDS)";
                loaded = true;
            }
            r.outcome = loaded ? Outcome::Found : Outcome::Failed;
            if (!loaded)
                r.why = "none of its maps could be read";
            return r;
        }
        r.outcome = Outcome::Missing;
        return r;
    }

    Result Pool::LoadMesh(const Job& job)
    {
        Result r;
        r.generation = job.generation;
        r.id = job.id;
        r.mesh = true;
        const Settings& s = job.settings;
        const std::string& name = job.candidates.front();
        const std::filesystem::path base = BasePath(s.root, name);
        std::filesystem::path file;
        for (const char* ext : { ".glb", ".gltf" })
            if (FileExists(WithSuffix(base, ext)))
            {
                file = WithSuffix(base, ext);
                break;
            }
        if (file.empty())
            return r;
        r.found = name;
        r.base = base;
        if (meshCpuBytes.load() >= MaxMeshCpuBytes)
        {
            r.outcome = Outcome::Failed;
            r.why = "the level's replacement meshes already hold 128 MB";
            return r;
        }
        std::string error;
        if (!LoadGltf(file, s.meshScale, s.maxSize, r.gltf, error))
        {
            r.outcome = Outcome::Failed;
            r.why = fmt::format("{}: {}", file.filename().string(), error);
            return r;
        }
        r.outcome = Outcome::Found;
        return r;
    }

    // ---- The frame's side: sets and meshes

    enum class State : uint8_t { Queued, Ready, Alias, Missing, Failed };

    struct Set
    {
        uint32_t id = 0;
        std::string name;
        State state = State::Queued;
        uint32_t aliasOf = 0;
        std::array<ID3D12Resource*, size_t(MapKind::Count)> resources{};
        std::array<uint32_t, size_t(MapKind::Count)> slots{ NoTexture, NoTexture, NoTexture, NoTexture, NoTexture };
        LooseMaterial material;
        uint64_t bytes = 0;
        char reliefKeys[2]{};   // their addresses stand for its normal and height map in the relief maps
    };
    std::deque<Set> sets;   // id = index + 1; never moved while the level lasts
    std::unordered_map<std::string, uint32_t> setByName;
    std::unordered_map<const void*, uint32_t> setByTexture;   // the game's D3D9 base texture -> set (0: none)

    struct MeshPartUse
    {
        uint64_t usedBy = 0;   // the original section's geometry key that took it
    };
    struct Mesh
    {
        std::string name;
        State state = State::Queued;
        GltfMesh gltf;                     // parts kept for the level (their images let go)
        std::vector<uint32_t> materials;   // set per glTF material (0: none)
        std::vector<MeshPartUse> uses;
        uint64_t cpuBytes = 0;
        bool logged = false;
    };
    std::unordered_map<std::string, Mesh> meshes;
    std::vector<std::string> meshNames;   // a mesh job's id - 1 -> its mesh's name

    Set* SetById(uint32_t id)
    {
        return id && id <= sets.size() ? &sets[id - 1] : nullptr;
    }

    // Follows aliases to the set that holds the textures
    Set* Resolve(uint32_t id)
    {
        Set* s = SetById(id);
        for (int depth = 0; s && s->state == State::Alias && depth < MaxAliasDepth; ++depth)
            s = SetById(s->aliasOf);
        return s && s->state != State::Alias ? s : nullptr;
    }

    struct Uploaded
    {
        ID3D12Resource* resource = nullptr;
        uint32_t slot = NoTexture;
    };

    // One image into a texture of ours and its view in a bindless slot
    Uploaded Upload(List* list, const Image& image, MapKind kind)
    {
        Uploaded out;
        if (image.data.empty() || image.mips == 0)
            return out;
        D3D12_RESOURCE_DESC desc{};
        desc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
        desc.Width = image.width;
        desc.Height = image.height;
        desc.DepthOrArraySize = 1;
        desc.MipLevels = static_cast<UINT16>(image.mips);
        desc.Format = image.format;
        desc.SampleDesc.Count = 1;
        std::vector<D3D12_PLACED_SUBRESOURCE_FOOTPRINT> footprints(image.mips);
        std::vector<UINT> rows(image.mips);
        std::vector<UINT64> rowBytes(image.mips);
        UINT64 total = 0;
        Dev()->GetCopyableFootprints(&desc, 0, image.mips, 0, footprints.data(), rows.data(), rowBytes.data(), &total);
        if (total == UINT64_MAX || total == 0)
            return out;
        for (uint32_t m = 0; m < image.mips; ++m)
            if (rows[m] != image.rows[m] || rowBytes[m] < image.rowBytes[m])
            {
                spdlog::warn("PathTracing: loose {} map: mip {} has {} rows of {} bytes, the GPU wants {} of {}", KindName(kind), m,
                    image.rows[m], image.rowBytes[m], rows[m], rowBytes[m]);
                return out;
            }
        // Not CreateBuffer: its failure stops the tracer, and a loose map that cannot be had only falls back
        Buffer upload;
        {
            D3D12_HEAP_PROPERTIES uploadHeap{ D3D12_HEAP_TYPE_UPLOAD };
            D3D12_RESOURCE_DESC bufferDesc{};
            bufferDesc.Dimension = D3D12_RESOURCE_DIMENSION_BUFFER;
            bufferDesc.Width = total;
            bufferDesc.Height = 1;
            bufferDesc.DepthOrArraySize = 1;
            bufferDesc.MipLevels = 1;
            bufferDesc.SampleDesc.Count = 1;
            bufferDesc.Layout = D3D12_TEXTURE_LAYOUT_ROW_MAJOR;
            void* mapped = nullptr;
            const HRESULT hr = Dev()->CreateCommittedResource(&uploadHeap, D3D12_HEAP_FLAG_NONE, &bufferDesc,
                D3D12_RESOURCE_STATE_GENERIC_READ, nullptr, __uuidof(ID3D12Resource), reinterpret_cast<void**>(&upload.resource));
            if (FAILED(hr) || FAILED(upload.resource->Map(0, nullptr, &mapped)))
            {
                spdlog::warn("PathTracing: loose {} map: no upload buffer of {} bytes ({:08x})", KindName(kind), total,
                    static_cast<uint32_t>(hr));
                if (upload.resource)
                    upload.resource->Release();
                return out;
            }
            upload.size = total;
            upload.mapped = static_cast<uint8_t*>(mapped);
        }
        for (uint32_t m = 0; m < image.mips; ++m)
            for (uint32_t y = 0; y < image.rows[m]; ++y)
                std::memcpy(upload.mapped + static_cast<size_t>(footprints[m].Offset) +
                        static_cast<size_t>(y) * footprints[m].Footprint.RowPitch,
                    image.data.data() + image.offsets[m] + static_cast<size_t>(y) * image.rowBytes[m], image.rowBytes[m]);
        D3D12_HEAP_PROPERTIES heap{ D3D12_HEAP_TYPE_DEFAULT };
        ID3D12Resource* resource = nullptr;
        const HRESULT created = Dev()->CreateCommittedResource(&heap, D3D12_HEAP_FLAG_NONE, &desc, D3D12_RESOURCE_STATE_COPY_DEST,
            nullptr, __uuidof(ID3D12Resource), reinterpret_cast<void**>(&resource));
        if (FAILED(created))
        {
            spdlog::warn("PathTracing: loose {} map {}x{} not created ({:08x})", KindName(kind), image.width, image.height,
                static_cast<uint32_t>(created));
            Release(upload);
            return out;
        }
        for (uint32_t m = 0; m < image.mips; ++m)
        {
            D3D12_TEXTURE_COPY_LOCATION dst{ resource, D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX };
            dst.SubresourceIndex = m;
            D3D12_TEXTURE_COPY_LOCATION src{ upload.resource, D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT };
            src.PlacedFootprint = footprints[m];
            list->CopyTextureRegion(&dst, 0, 0, 0, &src, nullptr);
        }
        Release(upload);   // kept until this submission's fence
        Transition(list, resource, D3D12_RESOURCE_STATE_COPY_DEST, D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
        const uint32_t slot = AllocateTextureSlot();
        if (slot == NoTexture)
        {
            DeferRelease(resource);
            return out;
        }
        constexpr uint32_t R = D3D12_SHADER_COMPONENT_MAPPING_FROM_MEMORY_COMPONENT_0;
        constexpr uint32_t One = D3D12_SHADER_COMPONENT_MAPPING_FORCE_VALUE_1;
        const bool singleChannel = image.format == DXGI_FORMAT_R8_UNORM || image.format == DXGI_FORMAT_R16_UNORM ||
            image.format == DXGI_FORMAT_BC4_UNORM || image.format == DXGI_FORMAT_BC4_SNORM;
        D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
        srv.Format = image.format;
        srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
        // A single channel reads as grey with alpha 1: a height map's min(r, a) (pt_primary.hlsl SampleHeight) is its r
        srv.Shader4ComponentMapping = singleChannel ? D3D12_ENCODE_SHADER_4_COMPONENT_MAPPING(R, R, R, One)
                                                    : D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
        srv.Texture2D.MipLevels = image.mips;
        Dev()->CreateShaderResourceView(resource, &srv, CpuHandle(TextureBase + slot));
        out.resource = resource;
        out.slot = slot;
        return out;
    }

    // A set's images on the GPU; its material filled from them
    void UploadSet(List* list, Set& set, Result& r, const std::string& label)
    {
        std::string what;
        for (size_t k = 0; k < r.images.size(); ++k)
        {
            Image& image = r.images[k];
            if (image.data.empty())
                continue;
            const Uploaded u = Upload(list, image, MapKind(k));
            if (!u.resource)
                continue;
            set.resources[k] = u.resource;
            set.slots[k] = u.slot;
            set.bytes += image.data.size();
            what += fmt::format("{}{} {}", what.empty() ? "" : ", ", KindName(MapKind(k)), image.source);
        }
        LooseMaterial& m = set.material;
        m.name = set.name;
        const auto slot = [&](MapKind k) { return set.slots[size_t(k)]; };
        m.albedo = slot(MapKind::Albedo);
        m.albedoDecodeSrgb = r.images[size_t(MapKind::Albedo)].decodeSrgb;
        m.albedoAlpha = r.images[size_t(MapKind::Albedo)].hasAlpha;
        m.normal = slot(MapKind::Normal);
        m.normalSigned = r.images[size_t(MapKind::Normal)].signedNormal;
        m.normalTwoChannel = r.images[size_t(MapKind::Normal)].twoChannel;
        m.height = slot(MapKind::Height);
        m.roughness = slot(MapKind::Roughness);
        m.metalness = slot(MapKind::Metalness);
        m.heightScale = r.heightScale;
        m.normalStrength = r.normalStrength;
        // Relief from its own files, read again on the relief worker when relief asks
        const auto& normalFile = r.files[size_t(MapKind::Normal)];
        const auto& heightFile = r.files[size_t(MapKind::Height)];
        if (m.normal != NoTexture && m.height != NoTexture && !normalFile.empty() && !heightFile.empty())
        {
            m.reliefNormalKey = &set.reliefKeys[0];
            m.reliefHeightKey = &set.reliefKeys[1];
            const bool flip = r.normalOpenGl;
            const float depth = r.reliefDepth >= 0 ? r.reliefDepth : Current().reliefDepth;
            const char* depthFrom = r.reliefDepth >= 0 ? "relief_depth" : "LooseReliefDepth (no relief_depth in its .pbr.json)";
            m.reliefReader = [normalFile, heightFile, flip, depth, depthFrom](ReliefSource& out)
            {
                out.depth = depth;
                out.depthFrom = depthFrom;
                std::string error;
                if (!ReadNormals(normalFile, flip, 1024, out.width, out.height, out.nx, out.ny, out.nz, error) ||
                    !ReadHeights(heightFile, out.width, out.height, out.heights, error))
                {
                    spdlog::info("PathTracing: loose relief maps not read: {}", error);
                    return false;
                }
                out.heightFormat = "loose " + heightFile.extension().string();
                return true;
            };
        }
        set.state = State::Ready;
        gpuBytes += set.bytes;
        spdlog::info("PathTracing: loose {} {}{}: {}; {:.1f} MB", label, set.name,
            r.found.empty() || r.found == set.name ? "" : fmt::format(" (as {})", r.found), what.empty() ? "nothing usable" : what,
            set.bytes / 1048576.0);
        for (auto& image : r.images)
            image = {};
    }

    uint32_t NewSet(const std::string& name)
    {
        Set& s = sets.emplace_back();
        s.id = static_cast<uint32_t>(sets.size());
        s.name = name;
        return s.id;
    }

    void Accept(List* list, Result& r)
    {
        if (r.generation != generation)
        {
            ++stats.staleAccept;
            return;
        }
        const Settings& s = Current();
        if (r.mesh)
        {
            if (r.id == 0 || r.id > meshNames.size())
            {
                ++stats.staleAccept;
                return;
            }
            const auto it = meshes.find(meshNames[r.id - 1]);
            if (it == meshes.end())
            {
                ++stats.staleAccept;
                return;
            }
            Mesh& mesh = it->second;
            ++(r.outcome == Outcome::Found ? stats.meshFound : r.outcome == Outcome::Missing ? stats.meshMissing : stats.meshFailed);
            if (r.outcome != Outcome::Found)
            {
                mesh.state = r.outcome == Outcome::Missing ? State::Missing : State::Failed;
                if (r.outcome == Outcome::Failed)
                    spdlog::warn("PathTracing: loose mesh {} is not used: {}", mesh.name, r.why);
                else if (s.verbose)
                    spdlog::info("PathTracing: no loose mesh for {}", mesh.name);
                return;
            }
            mesh.gltf = std::move(r.gltf);
            mesh.materials.assign(mesh.gltf.materials.size(), 0);
            for (size_t m = 0; m < mesh.gltf.materials.size(); ++m)
            {
                GltfMaterial& gm = mesh.gltf.materials[m];
                if (gm.albedo.data.empty() && gm.normal.data.empty() && gm.roughness.data.empty() && gm.metalness.data.empty() &&
                    !std::any_of(mesh.gltf.parts.begin(), mesh.gltf.parts.end(), [&](const MeshPart& p) { return p.materialIndex == int(m); }))
                    continue;
                const uint32_t id = NewSet(mesh.name + ":" + gm.name);
                Set& set = *SetById(id);
                Result images;
                images.images[size_t(MapKind::Albedo)] = std::move(gm.albedo);
                images.images[size_t(MapKind::Normal)] = std::move(gm.normal);
                images.images[size_t(MapKind::Roughness)] = std::move(gm.roughness);
                images.images[size_t(MapKind::Metalness)] = std::move(gm.metalness);
                UploadSet(list, set, images, "mesh material");
                set.material.fromMesh = true;
                if (!gm.hasMetallicRoughness)
                {
                    set.material.roughnessFactor = std::clamp(gm.roughnessFactor, 0.0f, 1.0f);
                    set.material.metallicFactor = std::clamp(gm.metallicFactor, 0.0f, 1.0f);
                }
                mesh.materials[m] = id;
                gm = {};
            }
            mesh.uses.assign(mesh.gltf.parts.size(), {});
            mesh.cpuBytes = mesh.gltf.cpuBytes;
            meshCpuBytes += mesh.cpuBytes;
            mesh.state = State::Ready;
            std::string parts;
            for (const MeshPart& p : mesh.gltf.parts)
                parts += fmt::format("{}{} ({} triangles)", parts.empty() ? "" : ", ", p.material.empty() ? "*" : p.material,
                    p.indices.size() / 3);
            spdlog::info("PathTracing: loose mesh {}: {}; {:.1f} MB", mesh.name, parts, mesh.cpuBytes / 1048576.0);
            return;
        }

        Set* set = SetById(r.id);
        if (!set || set->state != State::Queued)
        {
            ++stats.staleAccept;
            return;
        }
        ++(r.outcome == Outcome::Found ? stats.found : r.outcome == Outcome::Missing ? stats.missing
            : r.outcome == Outcome::Alias ? stats.alias : stats.failed);
        switch (r.outcome)
        {
        case Outcome::Missing:
            set->state = State::Missing;
            if (s.verbose)
                spdlog::info("PathTracing: no loose set for {}", set->name);
            break;
        case Outcome::Failed:
            set->state = State::Failed;
            spdlog::warn("PathTracing: loose set {} is not used: {}", set->name, r.why);
            break;
        case Outcome::Alias:
            set->state = State::Alias;
            set->aliasOf = r.aliasOf;
            if (s.verbose)
                spdlog::info("PathTracing: loose set {} shares {}'s files", set->name, SetById(r.aliasOf) ? SetById(r.aliasOf)->name : "?");
            break;
        case Outcome::Found:
            UploadSet(list, *set, r, "set");
            break;
        }
    }

    // The section's material name against a glTF material's: equal, or equal to its last part (Package.Group.Name)
    bool SameMaterial(const std::string& section, const std::string& gltf)
    {
        if (section.empty() || gltf.empty())
            return false;
        const auto shortName = [](const std::string& s) { const size_t dot = s.rfind('.'); return dot == std::string::npos ? s : s.substr(dot + 1); };
        return Lower(shortName(section)) == Lower(shortName(gltf));
    }

    uint32_t QueueMesh(const std::string& name)
    {
        Mesh& mesh = meshes[name];
        mesh.name = name;
        mesh.state = State::Queued;
        meshNames.push_back(name);
        ++stats.meshQueued;
        const auto id = static_cast<uint32_t>(meshNames.size());
        Job job;
        job.generation = generation;
        job.id = id;
        job.mesh = true;
        job.candidates = { name };
        job.settings = Current();
        Workers().Ask(std::move(job));
        return id;
    }
}

// ---- Capture side

bool pt::Loose::TexturesOn()
{
    return Current().textures;
}

bool pt::Loose::MeshesOn()
{
    return Current().meshes;
}

std::string pt::Loose::ObjectPath(const void* object)
{
    std::vector<std::string> parts;
    const void* o = object;
    for (int depth = 0; o && depth < 8; ++depth)
    {
        if (!scct::IsReadable(o, 0x24))
            return {};
        int32_t nameIndex = 0;
        const void* outer = nullptr;
        std::memcpy(&nameIndex, static_cast<const uint8_t*>(o) + 0x20, sizeof(nameIndex));
        std::memcpy(&outer, static_cast<const uint8_t*>(o) + 0x18, sizeof(outer));
        std::string name = NameOf(nameIndex);
        if (name.empty())
            return {};
        parts.push_back(std::move(name));
        o = outer;
    }
    if (o || parts.empty())
        return {};
    std::string path;
    for (auto it = parts.rbegin(); it != parts.rend(); ++it)
        path += (path.empty() ? "" : ".") + *it;
    return path;
}

void pt::Loose::NoteBaseTexture(IDirect3DBaseTexture9* d3d, const void* textureObject)
{
    if (!d3d || !textureObject || setByTexture.contains(d3d) || !Current().textures)
        return;
    ++stats.noted;
    const std::string path = ObjectPath(textureObject);
    if (path.empty())
    {
        if (++stats.noName <= 3)
            spdlog::info("PathTracing: loose set: the name of texture object {} cannot be read", textureObject);
        setByTexture.emplace(d3d, 0);
        return;
    }
    if (const auto known = setByName.find(path); known != setByName.end())
    {
        ++stats.knownName;
        setByTexture.emplace(d3d, known->second);
        return;
    }
    // Its own name first, then its _HI twin (or the name without _HI), then the texture it links as its high resolution
    std::vector<std::string> candidates{ path };
    candidates.push_back(EndsWithHi(path) ? path.substr(0, path.size() - 3) : path + "_HI");
    if (const void* linked = LinkedHiRes(textureObject); linked && linked != textureObject)
        if (std::string linkedPath = ObjectPath(linked); !linkedPath.empty() && Lower(linkedPath) != Lower(path) &&
            Lower(linkedPath) != Lower(candidates[1]))
            candidates.push_back(std::move(linkedPath));
    const uint32_t id = NewSet(path);
    setByName.emplace(path, id);
    setByTexture.emplace(d3d, id);
    if (++stats.queued <= 3 || Current().verbose)
        spdlog::info("PathTracing: loose set {}: looking under {}", path, BasePath(Current().root, path).string());
    Job job;
    job.generation = generation;
    job.id = id;
    job.candidates = std::move(candidates);
    job.settings = Current();
    Workers().Ask(std::move(job));
}

void pt::Loose::PrefetchMeshes(const std::vector<std::string>& names)
{
    if (!Current().meshes)
        return;
    size_t queued = 0;
    for (const auto& name : names)
        if (!name.empty() && !meshes.contains(name))
        {
            QueueMesh(name);
            ++queued;
        }
    spdlog::info("PathTracing: loose meshes: looking for {} of the level's static meshes", queued);
}

// ---- Backend side

namespace
{
    void LogSummary(const char* when)
    {
        const size_t waiting = pool ? pool->Waiting() : 0;
        const auto ready = std::count_if(sets.begin(), sets.end(), [](const Set& s) { return s.state == State::Ready; });
        const auto seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - levelStart).count();
        spdlog::info("PathTracing: loose assets {} ({:.0f} s, generation {}): textures noted {} (name unreadable {}, name known {}), "
            "sets asked {}: found {}, missing {}, failed {}, shared {}; still waiting {}; results of an old level dropped {} "
            "(workers) + {} (frame), let go by a reset {}; sets ready {}, {:.1f} MB of video memory; meshes asked {}: found {}, "
            "missing {}, failed {}", when, seconds, generation, stats.noted, stats.noName, stats.knownName, stats.queued,
            stats.found, stats.missing, stats.failed, stats.alias, waiting, pool ? pool->droppedOld.load() : 0u,
            stats.staleAccept, pool ? pool->discarded.load() : 0u, ready, gpuBytes.load() / 1048576.0, stats.meshQueued,
            stats.meshFound, stats.meshMissing, stats.meshFailed);
        summaryLogged = true;
        summaryResolved = stats.found + stats.missing + stats.failed + stats.alias + stats.meshFound + stats.meshMissing +
            stats.meshFailed;
    }
    std::chrono::steady_clock::time_point lastSummary{};
}

void pt::bk::LooseUpdate(List* list)
{
    const auto& s = Current();
    if (pool)
    {
        std::vector<Result> results = pool->Take(UploadBytesFrame);
        for (Result& r : results)
            Accept(list, r);
    }
    // Once a level: 10 s in; then again whenever the queue drains after more was asked (at most every 5 s)
    if (!s.enabled)
        return;
    const auto now = std::chrono::steady_clock::now();
    const uint32_t resolved = stats.found + stats.missing + stats.failed + stats.alias + stats.meshFound + stats.meshMissing +
        stats.meshFailed;
    if (!summaryLogged && now - levelStart >= std::chrono::seconds(10))
    {
        LogSummary("10 s into the level");
        lastSummary = now;
    }
    else if (summaryLogged && resolved != summaryResolved && now - lastSummary >= std::chrono::seconds(5) &&
        (!pool || pool->Waiting() == 0))
    {
        LogSummary("queue drained");
        lastSummary = now;
    }
}

pt::bk::LooseState pt::bk::LooseStateOf(IDirect3DBaseTexture9* baseTexture)
{
    if (!baseTexture || !settings.textures)
        return LooseState::None;
    const auto it = setByTexture.find(baseTexture);
    if (it == setByTexture.end() || it->second == 0)
        return LooseState::None;
    const Set* s = SetById(it->second);
    for (int depth = 0; s && s->state == State::Alias && depth < MaxAliasDepth; ++depth)
        s = SetById(s->aliasOf);
    if (!s)
        return LooseState::None;
    return s->state == State::Queued ? LooseState::Pending : s->state == State::Ready ? LooseState::Ready : LooseState::None;
}

const pt::bk::LooseMaterial* pt::bk::LooseByTexture(IDirect3DBaseTexture9* baseTexture)
{
    if (!baseTexture || !settings.textures)
        return nullptr;
    const auto it = setByTexture.find(baseTexture);
    if (it == setByTexture.end())
        return nullptr;
    const Set* s = Resolve(it->second);
    return s && s->state == State::Ready ? &s->material : nullptr;
}

const pt::bk::LooseMaterial* pt::bk::LooseById(uint32_t id)
{
    if (!settings.enabled)
        return nullptr;
    const Set* s = Resolve(id);
    return s && s->state == State::Ready ? &s->material : nullptr;
}

uint32_t pt::bk::LoosePending()
{
    return pool ? static_cast<uint32_t>(pool->Waiting()) : 0u;
}

bool pt::bk::LooseTexturesOn()
{
    return settings.textures;
}

std::string pt::bk::LooseDescribe(IDirect3DBaseTexture9* baseTexture)
{
    const auto it = setByTexture.find(baseTexture);
    if (it == setByTexture.end())
        return fmt::format("texture {} never noted", static_cast<const void*>(baseTexture));
    if (it->second == 0)
        return fmt::format("texture {} noted without a name", static_cast<const void*>(baseTexture));
    const Set* s = SetById(it->second);
    if (!s)
        return fmt::format("texture {} -> set {} gone (of {})", static_cast<const void*>(baseTexture), it->second, sets.size());
    return fmt::format("texture {} -> set {} {} state {} (generation {})", static_cast<const void*>(baseTexture), it->second,
        s->name, static_cast<int>(s->state), generation);
}

bool pt::bk::LooseLogOn()
{
    return settings.verbose;
}

bool pt::bk::LooseReliefOn()
{
    return settings.enabled && settings.relief;
}

float pt::bk::LooseHeightScale()
{
    return settings.heightScale;
}

bool pt::bk::LooseMeshesOn()
{
    return settings.meshes;
}

pt::bk::LooseShadingMode pt::bk::LooseShading()
{
    LooseShadingMode m;
    m.pbr = settings.pbr;
    m.gameAmbient = settings.pbrGameAmbient;
    m.lightLists = settings.pbrLightLists;
    m.gameResponse = settings.pbrGameResponse;
    m.debugRoughness = settings.debugRoughness;
    m.debugMetallic = settings.debugMetallic;
    return m;
}

void pt::bk::LooseReset()
{
    if (settings.enabled && (stats.noted || stats.meshQueued))
        LogSummary("before a reset");
    ++generation;
    if (pool)
        pool->Clear(generation);
    stats = {};
    levelStart = std::chrono::steady_clock::now();
    summaryLogged = false;
    summaryResolved = 0;
    uint32_t released = 0;
    for (Set& s : sets)
        for (size_t k = 0; k < s.resources.size(); ++k)
            if (s.resources[k] || s.slots[k] != NoTexture)
            {
                DeferRelease(s.resources[k], s.slots[k]);
                ++released;
            }
    if (released)
        spdlog::info("PathTracing: loose assets let go: {} sets, {} textures, {:.1f} MB; {} meshes", sets.size(), released,
            gpuBytes.load() / 1048576.0, meshes.size());
    sets.clear();
    setByName.clear();
    setByTexture.clear();
    meshes.clear();
    meshNames.clear();
    gpuBytes = 0;
    meshCpuBytes = 0;
}

void pt::bk::LooseForget(const void* texture)
{
    setByTexture.erase(texture);
}

pt::bk::LooseMeshUse pt::bk::LooseMeshFor(const std::string& meshName, const std::string& materialName, uint64_t geometryKey,
    LooseMeshPart& out)
{
    if (!settings.meshes || meshName.empty())
        return LooseMeshUse::Original;
    auto it = meshes.find(meshName);
    if (it == meshes.end())
    {
        QueueMesh(meshName);
        return LooseMeshUse::Wait;
    }
    Mesh& mesh = it->second;
    if (mesh.state == State::Queued)
        return LooseMeshUse::Wait;
    if (mesh.state != State::Ready)
        return LooseMeshUse::Original;
    const auto take = [&](size_t p)
    {
        mesh.uses[p].usedBy = geometryKey;
        const MeshPart& part = mesh.gltf.parts[p];
        out.vertices = &part.vertices;
        out.indices = &part.indices;
        out.material = part.materialIndex >= 0 && size_t(part.materialIndex) < mesh.materials.size() ? mesh.materials[part.materialIndex] : 0;
        return LooseMeshUse::Replace;
    };
    // The part named after this section's material
    for (size_t p = 0; p < mesh.gltf.parts.size(); ++p)
        if (SameMaterial(materialName, mesh.gltf.parts[p].material) &&
            (mesh.uses[p].usedBy == 0 || mesh.uses[p].usedBy == geometryKey))
            return take(p);
    // The catch-all part (unnamed, "*", or the mesh's only part) to the first section without one of its own
    for (size_t p = 0; p < mesh.gltf.parts.size(); ++p)
    {
        const std::string& n = mesh.gltf.parts[p].material;
        const bool catchAll = n.empty() || n == "*" || mesh.gltf.parts.size() == 1;
        if (catchAll && (mesh.uses[p].usedBy == 0 || mesh.uses[p].usedBy == geometryKey))
            return take(p);
    }
    if (!mesh.logged)
    {
        mesh.logged = true;
        spdlog::info("PathTracing: loose mesh {}: section {} has no part of its own and is not traced", meshName, materialName);
    }
    return LooseMeshUse::Drop;
}
