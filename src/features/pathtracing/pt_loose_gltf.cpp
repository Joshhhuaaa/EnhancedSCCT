#include "stdafx.h"
#include "pt_loose_internal.hpp"

#include <cmath>
#include <cstdlib>
#include <cstring>
#include <unordered_map>

#pragma warning(push, 0)
#define CGLTF_IMPLEMENTATION
#include "../../../external/cgltf/cgltf.h"   // MIT, single header: external/cgltf (docs/LooseAssetLoader.md)
#pragma warning(pop)

// Replacement meshes from glTF 2.0 (.gltf with its buffers and images, or .glb), read on the loose asset loader's worker
// threads into one part per glTF material: Unreal's axes and units, the gathered vertex layout, the material's maps
// decoded for upload. Only static meshes: skins, morph targets and animation are not read.

namespace
{
    using namespace pt::loose;

    constexpr size_t MaxPartVertices  = 1u << 20;   // gather.hlsl's one draw (pt_backend_scene.cpp MaxDrawVertices)
    constexpr size_t MaxPartTriangles = 1u << 20;
    constexpr uint64_t MaxMeshBytes   = 64ull << 20;   // of vertices and indices together

    std::wstring Wide(const char* utf8)
    {
        const int n = MultiByteToWideChar(CP_UTF8, 0, utf8, -1, nullptr, 0);
        std::wstring out(n > 0 ? n - 1 : 0, L'\0');
        if (n > 1)
            MultiByteToWideChar(CP_UTF8, 0, utf8, -1, out.data(), n);
        return out;
    }

    std::string Utf8(const std::filesystem::path& path)
    {
        const std::wstring w = path.wstring();
        const int n = WideCharToMultiByte(CP_UTF8, 0, w.c_str(), -1, nullptr, 0, nullptr, nullptr);
        std::string out(n > 0 ? n - 1 : 0, '\0');
        if (n > 1)
            WideCharToMultiByte(CP_UTF8, 0, w.c_str(), -1, out.data(), n, nullptr, nullptr);
        return out;
    }

    // cgltf's reads through wide paths (the default fopen takes the system code page)
    cgltf_result ReadFileCallback(const cgltf_memory_options*, const cgltf_file_options*, const char* path, cgltf_size* size, void** data)
    {
        FILE* file = _wfopen(Wide(path).c_str(), L"rb");
        if (!file)
            return cgltf_result_file_not_found;
        cgltf_size want = size ? *size : 0;
        if (want == 0)
        {
            _fseeki64(file, 0, SEEK_END);
            const __int64 length = _ftelli64(file);
            _fseeki64(file, 0, SEEK_SET);
            if (length <= 0 || length > (512ll << 20))
            {
                fclose(file);
                return cgltf_result_io_error;
            }
            want = static_cast<cgltf_size>(length);
        }
        void* bytes = std::malloc(want);   // freed by cgltf's default release (free)
        if (!bytes)
        {
            fclose(file);
            return cgltf_result_out_of_memory;
        }
        const size_t got = fread(bytes, 1, want, file);
        fclose(file);
        if (got != want)
        {
            std::free(bytes);
            return cgltf_result_io_error;
        }
        if (size)
            *size = want;
        *data = bytes;
        return cgltf_result_success;
    }

    // The encoded bytes of a glTF image: embedded in a buffer view, a data URI, or a file beside the .gltf
    bool ImageBytes(const cgltf_options& options, const cgltf_image* image, const std::filesystem::path& folder,
        std::vector<uint8_t>& bytes, std::filesystem::path& file, std::string& error)
    {
        bytes.clear();
        file.clear();
        if (image->buffer_view)
        {
            const uint8_t* data = cgltf_buffer_view_data(image->buffer_view);
            if (!data)
            {
                error = "its buffer view holds no data";
                return false;
            }
            bytes.assign(data, data + image->buffer_view->size);
            return true;
        }
        if (!image->uri)
        {
            error = "it has neither a URI nor a buffer view";
            return false;
        }
        if (std::strncmp(image->uri, "data:", 5) == 0)
        {
            const char* comma = std::strchr(image->uri, ',');
            if (!comma || comma - image->uri < 7 || std::strncmp(comma - 7, ";base64", 7) != 0)
            {
                error = "its data URI is not base64";
                return false;
            }
            const size_t encoded = std::strlen(comma + 1);
            const size_t decoded = encoded / 4 * 3 - (encoded >= 1 && comma[encoded] == '=') - (encoded >= 2 && comma[encoded - 1] == '=');
            void* out = nullptr;
            if (cgltf_load_buffer_base64(&options, decoded, comma + 1, &out) != cgltf_result_success || !out)
            {
                error = "its data URI cannot be decoded";
                return false;
            }
            bytes.assign(static_cast<uint8_t*>(out), static_cast<uint8_t*>(out) + decoded);
            std::free(out);
            return true;
        }
        std::string uri = image->uri;
        cgltf_decode_uri(uri.data());
        uri.resize(std::strlen(uri.c_str()));
        file = folder / std::filesystem::path(Wide(uri.c_str()));
        return true;
    }

    // A texture of a glTF material decoded as `options` asks; false (with a reason) when it cannot be
    bool LoadTexture(const cgltf_options& gltfOptions, const cgltf_texture_view& view, const std::filesystem::path& folder,
        const DecodeOptions& options, Image& out, std::string& error)
    {
        if (!view.texture || !view.texture->image)
            return false;
        if (view.texcoord != 0)
            spdlog::info("PathTracing: loose mesh texture uses TEXCOORD_{}; only TEXCOORD_0 is read", view.texcoord);
        std::vector<uint8_t> bytes;
        std::filesystem::path file;
        if (!ImageBytes(gltfOptions, view.texture->image, folder, bytes, file, error))
            return false;
        return file.empty() ? LoadMapFromMemory(bytes.data(), bytes.size(), options, out, error) : LoadMap(file, options, out, error);
    }

    struct Matrix
    {
        float m[16];   // column-major, as glTF
    };

    void Apply(const Matrix& t, const float p[3], float w, float out[3])
    {
        for (int r = 0; r < 3; ++r)
            out[r] = t.m[r] * p[0] + t.m[4 + r] * p[1] + t.m[8 + r] * p[2] + t.m[12 + r] * w;
    }

    // The inverse transpose of the upper 3x3 (for normals), as a column-major 4x4 without translation
    Matrix NormalMatrix(const Matrix& t)
    {
        const float a = t.m[0], b = t.m[4], c = t.m[8];
        const float d = t.m[1], e = t.m[5], f = t.m[9];
        const float g = t.m[2], h = t.m[6], i = t.m[10];
        // Cofactors: the inverse transpose is cofactor / det; the scale does not matter, the normal is normalized
        Matrix n{};
        n.m[0] = e * i - f * h;  n.m[4] = -(d * i - f * g); n.m[8] = d * h - e * g;
        n.m[1] = -(b * i - c * h); n.m[5] = a * i - c * g;  n.m[9] = -(a * h - b * g);
        n.m[2] = b * f - c * e;  n.m[6] = -(a * f - c * d); n.m[10] = a * e - b * d;
        const float det = a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g);
        if (det < 0)
            for (float& v : n.m)
                v = -v;
        n.m[15] = 1;
        return n;
    }

    struct Builder
    {
        float scale = 1.0f;
        std::unordered_map<const cgltf_material*, size_t> partOf;
        GltfMesh* mesh = nullptr;
        const cgltf_data* data = nullptr;
        uint32_t skipped = 0;
        std::string problem;

        MeshPart& Part(const cgltf_material* material)
        {
            const auto [it, added] = partOf.try_emplace(material, mesh->parts.size());
            if (added)
            {
                MeshPart part;
                part.material = material && material->name ? material->name : "";
                part.materialIndex = material ? static_cast<int>(cgltf_material_index(data, material)) : -1;
                mesh->parts.push_back(std::move(part));
            }
            return mesh->parts[it->second];
        }

        void Primitive(const cgltf_primitive& prim, const Matrix& world, const Matrix& normalWorld)
        {
            if (prim.type != cgltf_primitive_type_triangles)
            {
                ++skipped;
                return;
            }
            const cgltf_accessor* position = nullptr;
            const cgltf_accessor* normal = nullptr;
            const cgltf_accessor* uv = nullptr;
            for (size_t a = 0; a < prim.attributes_count; ++a)
            {
                const cgltf_attribute& attr = prim.attributes[a];
                if (attr.type == cgltf_attribute_type_position)
                    position = attr.data;
                else if (attr.type == cgltf_attribute_type_normal)
                    normal = attr.data;
                else if (attr.type == cgltf_attribute_type_texcoord && attr.index == 0)
                    uv = attr.data;
            }
            if (!position || position->count == 0)
            {
                ++skipped;
                return;
            }
            const size_t count = position->count;
            const size_t indexCount = prim.indices ? prim.indices->count : count;
            if (indexCount < 3)
                return;
            MeshPart& part = Part(prim.material);
            const size_t base = part.vertices.size() / 8;
            if (base + count > MaxPartVertices || part.indices.size() / 3 + indexCount / 3 > MaxPartTriangles)
            {
                problem = "a part has more than 1M vertices or triangles";
                return;
            }
            part.vertices.resize((base + count) * 8, 0.0f);
            for (size_t v = 0; v < count; ++v)
            {
                float p[3] = {}, w[3];
                cgltf_accessor_read_float(position, v, p, 3);
                Apply(world, p, 1.0f, w);
                float* out = &part.vertices[(base + v) * 8];
                // Unreal (x, y, z) = glTF (x, z, y): Z up and the handedness turned with one swap
                out[0] = w[0] * scale;
                out[1] = w[2] * scale;
                out[2] = w[1] * scale;
                if (normal)
                {
                    float n[3] = { 0, 0, 1 }, wn[3];
                    cgltf_accessor_read_float(normal, v, n, 3);
                    Apply(normalWorld, n, 0.0f, wn);
                    const float len = std::sqrt(wn[0] * wn[0] + wn[1] * wn[1] + wn[2] * wn[2]);
                    if (len > 1e-8f)
                    {
                        out[3] = wn[0] / len;
                        out[4] = wn[2] / len;
                        out[5] = wn[1] / len;
                    }
                }
                if (uv)
                {
                    float t[2] = {};
                    cgltf_accessor_read_float(uv, v, t, 2);
                    out[6] = t[0];
                    out[7] = t[1];
                }
            }
            const size_t firstIndex = part.indices.size();
            for (size_t i = 0; i + 2 < indexCount; i += 3)
            {
                uint32_t tri[3];
                bool ok = true;
                for (int k = 0; k < 3; ++k)
                {
                    const size_t index = prim.indices ? cgltf_accessor_read_index(prim.indices, i + k) : i + k;
                    ok = ok && index < count;
                    tri[k] = static_cast<uint32_t>(base + std::min(index, count - 1));
                }
                if (!ok)
                    continue;
                // The axis swap mirrors: the winding turned with it keeps the faces' fronts
                part.indices.push_back(tri[0]);
                part.indices.push_back(tri[2]);
                part.indices.push_back(tri[1]);
            }
            if (!normal)
            {
                // Area-weighted vertex normals of this primitive's triangles
                for (size_t i = firstIndex; i + 2 < part.indices.size(); i += 3)
                {
                    float* a = &part.vertices[part.indices[i] * 8ull];
                    float* b = &part.vertices[part.indices[i + 1] * 8ull];
                    float* c = &part.vertices[part.indices[i + 2] * 8ull];
                    const float e1[3] = { b[0] - a[0], b[1] - a[1], b[2] - a[2] };
                    const float e2[3] = { c[0] - a[0], c[1] - a[1], c[2] - a[2] };
                    const float n[3] = { e1[1] * e2[2] - e1[2] * e2[1], e1[2] * e2[0] - e1[0] * e2[2], e1[0] * e2[1] - e1[1] * e2[0] };
                    for (float* v : { a, b, c })
                        for (int k = 0; k < 3; ++k)
                            v[3 + k] += n[k];
                }
                for (size_t v = base; v < base + count; ++v)
                {
                    float* out = &part.vertices[v * 8];
                    const float len = std::sqrt(out[3] * out[3] + out[4] * out[4] + out[5] * out[5]);
                    if (len > 1e-12f)
                        out[3] /= len, out[4] /= len, out[5] /= len;
                    else
                        out[3] = 0, out[4] = 0, out[5] = 1;
                }
            }
        }

        void Node(const cgltf_node* node, int depth)
        {
            if (!node || depth > 64 || !problem.empty())
                return;
            if (node->mesh)
            {
                Matrix world{};
                cgltf_node_transform_world(node, world.m);
                const Matrix normalWorld = NormalMatrix(world);
                for (size_t p = 0; p < node->mesh->primitives_count && problem.empty(); ++p)
                    Primitive(node->mesh->primitives[p], world, normalWorld);
            }
            for (size_t c = 0; c < node->children_count; ++c)
                Node(node->children[c], depth + 1);
        }
    };
}

bool pt::loose::LoadGltf(const std::filesystem::path& file, float scale, uint32_t maxTextureSize, GltfMesh& out, std::string& error)
{
    out = {};
    EnsureCom();
    cgltf_options options{};
    options.file.read = ReadFileCallback;
    const std::string path = Utf8(file);
    cgltf_data* data = nullptr;
    cgltf_result result = cgltf_parse_file(&options, path.c_str(), &data);
    if (result != cgltf_result_success || !data)
    {
        error = fmt::format("not a glTF file cgltf can parse (result {})", static_cast<int>(result));
        return false;
    }
    result = cgltf_load_buffers(&options, data, path.c_str());
    if (result != cgltf_result_success)
    {
        cgltf_free(data);
        error = fmt::format("its buffers cannot be loaded (result {})", static_cast<int>(result));
        return false;
    }
    if (cgltf_validate(data) != cgltf_result_success)
    {
        cgltf_free(data);
        error = "it does not validate";
        return false;
    }

    // The asset's own scale (asset.extras.scct_scale) times the setting's
    if (data->asset.extras.data)
    {
        Json extras;
        std::string jsonError;
        if (ParseJson(data->asset.extras.data, extras, jsonError))
            if (const auto s = extras.Number("scct_scale"); s && *s > 0)
                scale *= static_cast<float>(*s);
    }

    Builder builder;
    builder.scale = scale;
    builder.mesh = &out;
    builder.data = data;
    const cgltf_scene* scene = data->scene ? data->scene : (data->scenes_count ? &data->scenes[0] : nullptr);
    if (scene)
        for (size_t n = 0; n < scene->nodes_count; ++n)
            builder.Node(scene->nodes[n], 0);
    else
        for (size_t n = 0; n < data->nodes_count; ++n)
            if (!data->nodes[n].parent)
                builder.Node(&data->nodes[n], 0);
    if (!builder.problem.empty())
    {
        cgltf_free(data);
        error = builder.problem;
        out = {};
        return false;
    }
    if (builder.skipped)
        spdlog::info("PathTracing: loose mesh {}: {} primitives that are not triangle lists left out", file.string(), builder.skipped);
    std::erase_if(out.parts, [](const MeshPart& p) { return p.indices.empty(); });
    for (const MeshPart& p : out.parts)
        out.cpuBytes += p.vertices.size() * sizeof(float) + p.indices.size() * sizeof(uint32_t);
    if (out.parts.empty() || out.cpuBytes > MaxMeshBytes)
    {
        cgltf_free(data);
        error = out.parts.empty() ? "no triangles in it" : fmt::format("{} MB of geometry is more than the 64 MB a mesh may have",
            out.cpuBytes >> 20);
        out = {};
        return false;
    }

    // The materials the parts use, their maps decoded. glTF normal maps are in the OpenGL convention (+y up the image):
    // turned into the tracer's DirectX one.
    const std::filesystem::path folder = file.parent_path();
    out.materials.resize(data->materials_count);
    for (size_t m = 0; m < data->materials_count; ++m)
    {
        const cgltf_material& src = data->materials[m];
        GltfMaterial& dst = out.materials[m];
        dst.name = src.name ? src.name : "";
        if (!std::any_of(out.parts.begin(), out.parts.end(), [&](const MeshPart& p) { return p.materialIndex == static_cast<int>(m); }))
            continue;
        std::string why;
        const auto load = [&](const cgltf_texture_view& view, DecodeOptions o, Image& image, const char* what)
        {
            o.maxSize = maxTextureSize;
            why.clear();
            if (view.texture && !LoadTexture(options, view, folder, o, image, why))
                spdlog::warn("PathTracing: loose mesh {}: material {}: its {} map is not used: {}", file.string(), dst.name, what, why);
        };
        if (src.has_pbr_metallic_roughness)
        {
            const auto& pbr = src.pbr_metallic_roughness;
            load(pbr.base_color_texture, { MapKind::Albedo }, dst.albedo, "base colour");
            if (pbr.base_color_texture.texture &&
                (pbr.base_color_factor[0] != 1 || pbr.base_color_factor[1] != 1 || pbr.base_color_factor[2] != 1))
                spdlog::info("PathTracing: loose mesh {}: material {}: its base colour factor is not applied over its texture",
                    file.string(), dst.name);
            dst.roughnessFactor = pbr.roughness_factor;
            dst.metallicFactor = pbr.metallic_factor;
            if (pbr.metallic_roughness_texture.texture)
            {
                DecodeOptions rough{ MapKind::Roughness };
                rough.channel = 1;
                rough.scale = pbr.roughness_factor;
                DecodeOptions metal{ MapKind::Metalness };
                metal.channel = 2;
                metal.scale = pbr.metallic_factor;
                load(pbr.metallic_roughness_texture, rough, dst.roughness, "roughness");
                load(pbr.metallic_roughness_texture, metal, dst.metalness, "metalness");
                dst.hasMetallicRoughness = !dst.roughness.data.empty();
            }
        }
        DecodeOptions normal{ MapKind::Normal };
        normal.flipGreen = true;
        load(src.normal_texture, normal, dst.normal, "normal");
    }
    cgltf_free(data);
    return true;
}
