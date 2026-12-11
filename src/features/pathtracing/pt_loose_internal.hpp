#pragma once

// Shared by the loose asset loader's files (pt_loose_assets.cpp, pt_loose_image.cpp, pt_loose_gltf.cpp): CPU images in
// the form they are uploaded in, their decoders, a small JSON reader and the glTF mesh reader. Everything here runs on
// the loader's worker threads (or the relief worker's) and touches neither the game nor the GPU.

#include <dxgiformat.h>
#include <cstdint>
#include <filesystem>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <vector>

namespace pt::loose
{
    // ---- Images

    enum class MapKind : uint8_t { Albedo, Normal, Height, Roughness, Metalness, Count };
    constexpr const char* MapSuffix[] = { "_albedo", "_normal", "_height", "_roughness", "_metalness" };   // by MapKind
    const char* KindName(MapKind kind);   // "albedo", "normal", ...

    // A texture ready to upload: its mips one after another, each row (of blocks) tightly packed
    struct Image
    {
        DXGI_FORMAT format = DXGI_FORMAT_UNKNOWN;   // the resource's format, which its view uses too
        uint32_t width = 0, height = 0, mips = 0;
        std::vector<uint8_t>  data;
        std::vector<size_t>   offsets;    // per mip: where it starts in data
        std::vector<uint32_t> rowBytes;   // per mip: bytes of a row (of 4x4 blocks for BC formats)
        std::vector<uint32_t> rows;       // per mip: rows (of blocks)
        bool decodeSrgb = false;          // colour in a format without an sRGB view: the tracer decodes it
        bool hasAlpha = false;            // an albedo whose alpha varies (cut-outs)
        bool signedNormal = false;        // a normal map stored -1..1
        bool twoChannel = false;          // a normal map of x and y only: z = sqrt(1 - x^2 - y^2)
        std::string source;               // for the log: "png 1024x1024", "dds BC7", ...
    };

    struct DecodeOptions
    {
        MapKind  kind = MapKind::Albedo;
        uint32_t maxSize = 1024;      // larger maps are halved until they fit (DDS: their first mips skipped)
        bool     flipGreen = false;   // a normal map in the OpenGL convention (+y up the image): turned into DirectX
        float    scale = 1.0f;        // roughness and metalness: times this (PNG only)
        int      channel = -1;        // roughness / metalness from one channel of a colour image (glTF: g, b); -1: grey
    };

    // A map from a file: .dds as it is (BC1..5, BC7, R8, R8G8, R16, RGBA8, BGRA8), anything else through WIC (PNG,
    // JPEG, TGA...) with a mip chain made here. False with the reason in error.
    bool LoadMap(const std::filesystem::path& file, const DecodeOptions& options, Image& out, std::string& error);
    // The same from encoded bytes in memory (a glTF image embedded in its .glb or a data URI): WIC formats only
    bool LoadMapFromMemory(const void* bytes, size_t size, const DecodeOptions& options, Image& out, std::string& error);

    // For relief (pt_relief_map.cpp's reader): a normal map's normals (-1..1, DirectX convention) at its first level no
    // larger than maxSide, and a height map's heights (0..1) resampled onto that grid
    bool ReadNormals(const std::filesystem::path& file, bool flipGreen, uint32_t maxSide, uint32_t& width, uint32_t& height,
        std::vector<float>& nx, std::vector<float>& ny, std::vector<float>& nz, std::string& error);
    bool ReadHeights(const std::filesystem::path& file, uint32_t width, uint32_t height, std::vector<float>& out,
        std::string& error);

    // COM for WIC on the calling thread, once
    void EnsureCom();

    // ---- JSON (the sets' .pbr.json and glTF extras): enough of it for small files of settings

    struct Json
    {
        enum class Type : uint8_t { Null, Bool, Number, String, Array, Object } type = Type::Null;
        bool boolean = false;
        double number = 0;
        std::string string;
        std::vector<Json> items;                                // Array
        std::vector<std::pair<std::string, Json>> members;      // Object, in file order

        const Json* Find(std::string_view key) const;
        std::optional<double> Number(std::string_view key) const;
        std::optional<std::string> String(std::string_view key) const;
        std::optional<bool> Bool(std::string_view key) const;
    };
    bool ParseJson(std::string_view text, Json& out, std::string& error);

    // ---- glTF 2.0 meshes (pt_loose_gltf.cpp)

    // One part of a replacement mesh per glTF material: in Unreal's axes and units, the gathered vertex layout
    struct MeshPart
    {
        std::string material;            // the glTF material's name (matched to the original sections' materials)
        std::vector<float> vertices;     // 8 floats a vertex: position, normal, uv
        std::vector<uint32_t> indices;   // triangle list
        int materialIndex = -1;          // into GltfMesh::materials
    };

    struct GltfMaterial
    {
        std::string name;
        // Each map decoded and ready, or empty (data.empty())
        Image albedo, normal, roughness, metalness;
        float roughnessFactor = 1.0f, metallicFactor = 1.0f;
        bool  hasMetallicRoughness = false;
    };

    struct GltfMesh
    {
        std::vector<MeshPart> parts;
        std::vector<GltfMaterial> materials;
        uint64_t cpuBytes = 0;
    };

    // The file's default scene (or all its nodes), every triangle primitive placed by its node, positions times scale,
    // glTF's axes turned into Unreal's: Unreal (x, y, z) = glTF (x, z, y). Its materials' textures decoded too.
    bool LoadGltf(const std::filesystem::path& file, float scale, uint32_t maxTextureSize, GltfMesh& out, std::string& error);
}
