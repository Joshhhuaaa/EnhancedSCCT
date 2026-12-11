#include "stdafx.h"
#include "config.hpp"
#include "pt_backend_internal.hpp"

// Debug: PathTracingSelfTest = 1 traces a small synthetic scene (a textured floor, a box and a wall, one point
// light) built from real D3D9 buffers, and composites it into the back buffer at every Present. It exercises the
// whole backend (unwrap, gather, BLAS/TLAS, trace, denoise, composite) without the capture hooks. With
// PathTracingDebugView = 6 it shows the test pattern instead.

static Config::Value bPtSelfTest("Graphics", "PathTracingSelfTest", 0);

namespace
{
    using Present_t = HRESULT (STDMETHODCALLTYPE*)(IDirect3DDevice9*, const RECT*, const RECT*, HWND, const RGNDATA*);
    constexpr size_t Slot_Present = 17;

    struct Vertex
    {
        float x, y, z;
        float nx, ny, nz;
        float u, v;
    };

    Present_t realPresent = nullptr;
    IDirect3DVertexBuffer9* vb = nullptr;
    IDirect3DIndexBuffer9*  ib = nullptr;
    IDirect3DTexture9*      checker = nullptr;
    IDirect3DTexture9*      floorNormals = nullptr;
    IDirect3DTexture9*      target = nullptr;   // stands in for the engine's scene colour texture
    uint32_t floorIndices = 0, boxIndices = 0;
    uint64_t frameIndex = 0;
    bool     failed = false;
    bool     logged = false;

    struct Mesh
    {
        std::vector<Vertex> vertices;
        std::vector<uint16_t> indices;
    };

    void Quad(Mesh& mesh, pt::Float3 o, pt::Float3 a, pt::Float3 b, pt::Float3 n, float uvScale)
    {
        auto& v = mesh.vertices;
        auto& i = mesh.indices;
        const auto base = static_cast<uint16_t>(v.size());
        v.push_back({ o.x, o.y, o.z, n.x, n.y, n.z, 0, 0 });
        v.push_back({ o.x + a.x, o.y + a.y, o.z + a.z, n.x, n.y, n.z, uvScale, 0 });
        v.push_back({ o.x + a.x + b.x, o.y + a.y + b.y, o.z + a.z + b.z, n.x, n.y, n.z, uvScale, uvScale });
        v.push_back({ o.x + b.x, o.y + b.y, o.z + b.z, n.x, n.y, n.z, 0, uvScale });
        for (uint16_t k : { 0, 1, 2, 0, 2, 3 })
            i.push_back(static_cast<uint16_t>(base + k));
    }

    bool CreateScene(IDirect3DDevice9* device)
    {
        Mesh mesh;
        const auto& v = mesh.vertices;
        const auto& i = mesh.indices;
        Quad(mesh, { -1500, -1500, 0 }, { 3000, 0, 0 }, { 0, 3000, 0 }, { 0, 0, 1 }, 8);
        floorIndices = static_cast<uint32_t>(i.size());
        // Box of 300 on a side
        Quad(mesh, { -150, -150, 0 }, { 0, 300, 0 }, { 0, 0, 300 }, { -1, 0, 0 }, 1);
        Quad(mesh, { 150, -150, 0 }, { 0, 0, 300 }, { 0, 300, 0 }, { 1, 0, 0 }, 1);
        Quad(mesh, { -150, -150, 0 }, { 0, 0, 300 }, { 300, 0, 0 }, { 0, -1, 0 }, 1);
        Quad(mesh, { -150, 150, 0 }, { 300, 0, 0 }, { 0, 0, 300 }, { 0, 1, 0 }, 1);
        Quad(mesh, { -150, -150, 300 }, { 300, 0, 0 }, { 0, 300, 0 }, { 0, 0, 1 }, 1);
        // Wall behind the box
        Quad(mesh, { -1500, 600, 0 }, { 3000, 0, 0 }, { 0, 0, 800 }, { 0, -1, 0 }, 4);
        boxIndices = static_cast<uint32_t>(i.size()) - floorIndices;

        void* data = nullptr;
        if (FAILED(device->CreateVertexBuffer(static_cast<UINT>(v.size() * sizeof(Vertex)), D3DUSAGE_WRITEONLY, 0, D3DPOOL_MANAGED, &vb, nullptr)) ||
            FAILED(vb->Lock(0, 0, &data, 0)))
            return false;
        memcpy(data, v.data(), v.size() * sizeof(Vertex));
        vb->Unlock();

        if (FAILED(device->CreateIndexBuffer(static_cast<UINT>(i.size() * 2), D3DUSAGE_WRITEONLY, D3DFMT_INDEX16, D3DPOOL_MANAGED, &ib, nullptr)) ||
            FAILED(ib->Lock(0, 0, &data, 0)))
            return false;
        memcpy(data, i.data(), i.size() * 2);
        ib->Unlock();

        D3DLOCKED_RECT lr{};
        if (FAILED(device->CreateTexture(64, 64, 1, 0, D3DFMT_A8R8G8B8, D3DPOOL_MANAGED, &checker, nullptr)) ||
            FAILED(checker->LockRect(0, &lr, nullptr, 0)))
            return false;
        for (int y = 0; y < 64; y++)
            for (int x = 0; x < 64; x++)
                static_cast<uint32_t*>(lr.pBits)[y * lr.Pitch / 4 + x] = ((x / 8 + y / 8) & 1) ? 0xFFE0E0E0 : 0xFF406080;
        checker->UnlockRect(0);
        if (FAILED(device->CreateTexture(2, 1, 1, 0, D3DFMT_A8R8G8B8, D3DPOOL_MANAGED, &floorNormals, nullptr)) ||
            FAILED(floorNormals->LockRect(0, &lr, nullptr, 0)))
            return false;
        auto* normals = static_cast<uint32_t*>(lr.pBits);
        normals[0] = 0xff8080ff; // flat
        normals[1] = 0xffc080ee; // tilted toward the floor's U axis
        floorNormals->UnlockRect(0);
        return true;
    }

    pt::Float3 Normalize(pt::Float3 a)
    {
        const float l = std::sqrt(a.x * a.x + a.y * a.y + a.z * a.z);
        return { a.x / l, a.y / l, a.z / l };
    }

    pt::Float3 Cross(pt::Float3 a, pt::Float3 b)
    {
        return { a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x };
    }

    float Dot(pt::Float3 a, pt::Float3 b)
    {
        return a.x * b.x + a.y * b.y + a.z * b.z;
    }

    // D3DXMatrixLookAtLH and D3DXMatrixPerspectiveFovLH, row vectors, Z up
    pt::Camera MakeCamera(uint32_t width, uint32_t height, float angle)
    {
        const pt::Float3 eye{ -900 * std::cos(angle), -900 * std::sin(angle) - 300, 500 };
        const pt::Float3 at{ 0, 0, 100 };
        const pt::Float3 z = Normalize({ at.x - eye.x, at.y - eye.y, at.z - eye.z });
        const pt::Float3 x = Normalize(Cross({ 0, 0, 1 }, z));
        const pt::Float3 y = Cross(z, x);

        pt::Camera c;
        c.worldToView = { { { x.x, y.x, z.x, 0 }, { x.y, y.y, z.y, 0 }, { x.z, y.z, z.z, 0 }, { -Dot(x, eye), -Dot(y, eye), -Dot(z, eye), 1 } } };
        const float n = 10.0f, f = 100000.0f;
        const float ys = 1.0f / std::tan(0.5f * 1.3f);
        const float xs = ys * height / width;
        c.viewToClip = { { { xs, 0, 0, 0 }, { 0, ys, 0, 0 }, { 0, 0, f / (f - n), 1 }, { 0, 0, -n * f / (f - n), 0 } } };
        c.position = eye;
        c.width = width;
        c.height = height;
        c.valid = true;
        return c;
    }

    pt::DrawPacket Draw(uint64_t key, uint32_t startIndex, uint32_t count, IDirect3DBaseTexture9* texture, pt::Float4 tint)
    {
        pt::DrawPacket d;
        d.geometryKey = key;
        d.streams[0] = { vb, 0, sizeof(Vertex) };
        d.position = { 0, 0, D3DDECLTYPE_FLOAT3 };
        d.normal = { 0, 12, D3DDECLTYPE_FLOAT3 };
        d.texcoord = { 0, 24, D3DDECLTYPE_FLOAT2 };
        d.indexBuffer = ib;
        d.indexFormat = D3DFMT_INDEX16;
        d.primitive = D3DPT_TRIANGLELIST;
        d.numVertices = 28;
        d.startIndex = startIndex;
        d.primitiveCount = count / 3;
        d.localToWorld = { { { 1, 0, 0, 0 }, { 0, 1, 0, 0 }, { 0, 0, 1, 0 }, { 0, 0, 0, 1 } } };
        d.albedo = texture;
        d.tint = tint;
        return d;
    }

    HRESULT STDMETHODCALLTYPE Present_Hook(IDirect3DDevice9* device, const RECT* src, const RECT* dst, HWND window, const RGNDATA* dirty)
    {
        if (!failed && !vb && !CreateScene(device))
        {
            spdlog::error("PathTracing: self test scene creation failed");
            failed = true;
        }

        IDirect3DSurface9* backBuffer = nullptr;
        IDirect3DSurface9* surface = nullptr;
        if (!failed && SUCCEEDED(device->GetBackBuffer(0, 0, D3DBACKBUFFER_TYPE_MONO, &backBuffer)))
        {
            D3DSURFACE_DESC desc{};
            backBuffer->GetDesc(&desc);
            if (!target && FAILED(device->CreateTexture(desc.Width, desc.Height, 1, D3DUSAGE_RENDERTARGET, D3DFMT_A8R8G8B8,
                    D3DPOOL_DEFAULT, &target, nullptr)))
                failed = true;
            if (target)
                target->GetSurfaceLevel(0, &surface);
        }

        if (surface)
        {
            D3DSURFACE_DESC desc{};
            surface->GetDesc(&desc);
            device->StretchRect(backBuffer, nullptr, surface, nullptr, D3DTEXF_NONE);

            // The frame index the backend tags dynamic gathers with comes from the capture side
            pt::Capture::BeginFrame();
            pt::Frame frame;
            frame.index = pt::Capture::Current().index;
            frame.levelChanged = frameIndex++ == 0;
            frame.camera = MakeCamera(desc.Width, desc.Height, 0.6f + 0.004f * static_cast<float>(frameIndex % 600));
            frame.draws.push_back(Draw(1, 0, floorIndices, checker, { 1, 1, 1, 1 }));
            frame.draws.back().normalMap = floorNormals;

            // The box and wall bob up and down as a dynamic draw, gathered when "issued"
            pt::DrawPacket moving = Draw(2, floorIndices, boxIndices, nullptr, { 0.9f, 0.5f, 0.3f, 1 });
            moving.dynamic = true;
            moving.specularStrength = 1;
            moving.specularExponent = 96;
            moving.localToWorld.m[3][2] = 60.0f * std::sin(0.02f * static_cast<float>(frameIndex)) + 60.0f;
            frame.draws.push_back(moving);
            pt::Backend::OnDynamicDraw(device, moving, 1);
            pt::Light light;
            light.position = { 300, -400, 450 };
            light.color = { 1.6f, 1.4f, 1.1f };
            light.radius = 2500;
            light.specularColor = light.color;
            light.specularRadius = light.radius;
            frame.lights.push_back(light);
            frame.ambient = { 0.03f, 0.03f, 0.04f };

            const bool ok = pt::Backend::RenderAndComposite(device, frame, surface, false);
            if (!logged || (frame.index % 600) == 0)
                spdlog::info("PathTracing: self test frame {} composite {}", frame.index, ok);
            logged = true;
            device->StretchRect(surface, nullptr, backBuffer, nullptr, D3DTEXF_NONE);
            surface->Release();
        }
        if (backBuffer)
            backBuffer->Release();

        return realPresent(device, src, dst, window, dirty);
    }
}

void pt::bk::SelfTestInstall(IDirect3DDevice9* device)
{
    if (bPtSelfTest == 0)
        return;

    void** vtable = *reinterpret_cast<void***>(device);
    DWORD oldProtect;
    if (vtable[Slot_Present] == reinterpret_cast<void*>(&Present_Hook) ||
        !VirtualProtect(&vtable[Slot_Present], sizeof(void*), PAGE_READWRITE, &oldProtect))
        return;
    realPresent = reinterpret_cast<Present_t>(vtable[Slot_Present]);
    vtable[Slot_Present] = reinterpret_cast<void*>(&Present_Hook);
    VirtualProtect(&vtable[Slot_Present], sizeof(void*), oldProtect, &oldProtect);
    spdlog::info("PathTracing: self test on, tracing a synthetic scene into the back buffer at Present");
}
