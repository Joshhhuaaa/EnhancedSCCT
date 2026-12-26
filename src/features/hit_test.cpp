#include "stdafx.h"
#include "feature.hpp"
#include "scct_globals.hpp"

#include <d3d9.h>

// Stock PushHit/PopHit locks the backbuffer to read an 8x8 marker for every hit, causing
// a GPU/CPU sync each time. Batch the rects into an atlas and read them back once at Unlock
// to significantly improve selection speed.
namespace
{
    // false = stock PushHit/PopHit (the A/B control for a timing or correctness comparison)
    constexpr bool kFastHitTest = true;

    // FD3DRenderInterface
    constexpr ptrdiff_t RenDev   = 0x1A4;
    constexpr ptrdiff_t HitStack = 0x330;   // TArray<BYTE>: Data, Num (+0x334), Max (+0x338)
    constexpr ptrdiff_t HitData  = 0x33C;
    constexpr ptrdiff_t HitSize  = 0x340;
    constexpr ptrdiff_t HitCount = 0x344;

    // UD3DRenderDevice
    constexpr ptrdiff_t LockedViewport = 0x46BC;
    constexpr ptrdiff_t Direct3DDevice = 0x4D3C;

    // UViewport::HitX, followed by HitY, HitXL, HitYL
    constexpr ptrdiff_t HitX = 0x1A0;


    constexpr int   HitMax    = 8;      // HIT_SIZE
    constexpr DWORD IgnorePix = 0xfe0d; // IGNOREPIX, as the 32-bit path stores it

    constexpr int AtlasW = 1024;
    constexpr int AtlasH = 512;
    constexpr int Tiles  = (AtlasW / HitMax) * (AtlasH / HitMax);

    struct TArray { uint8_t* Data; int Num; int Max; };

    struct Save
    {
        IDirect3DSurface9* surface = nullptr;
        RECT rect{};
        bool ok = false;
    };

    struct Pending
    {
        RECT   rect;
        int    tile;
        size_t offset;
        int    num;
        int    count;
        int    force;
    };

    SafetyHookInline shPushHit{};
    SafetyHookInline shPopHit{};
    SafetyHookInline shUnlock{};
    SafetyHookInline shSetRes{};

    int  (__fastcall* TArrayAdd)(TArray*, void*, int) = nullptr;               // TArray<BYTE>::Add(n), returns the old Num
    void (__fastcall* TArrayRemove)(TArray*, void*, int, int, int) = nullptr;  // FArray::Remove(Index, Count, ElementSize)

    IDirect3DDevice9*  device    = nullptr; // the engine's own, not referenced
    IDirect3DSurface9* atlas     = nullptr;
    IDirect3DSurface9* atlasCopy = nullptr;
    D3DFORMAT          targetFormat = D3DFMT_UNKNOWN;
    std::vector<Save>  saves;
    int                depth     = 0;

    std::vector<Pending> pending;
    std::vector<uint8_t> snapshots;

    // Counters for the log line Unlock prints per hit frame
    int framePushes = 0, framePops = 0, frameHits = 0;

    bool Active()
    {
        return scct::GIsEditor != 0;
    }

    void ReleaseAll()
    {
        for (auto& save : saves)
            if (save.surface)
                save.surface->Release();
        saves.clear();
        depth = 0;
        pending.clear();
        snapshots.clear();

        if (atlasCopy) atlasCopy->Release();
        if (atlas)     atlas->Release();
        atlasCopy = atlas = nullptr;
        device = nullptr;
    }

    // Surfaces are kept across clicks. SetRes drops them before the editor device is Reset.
    bool Acquire(uint8_t* self)
    {
        auto current = *reinterpret_cast<IDirect3DDevice9**>(*reinterpret_cast<uint8_t**>(self + RenDev) + Direct3DDevice);
        if (current == device)
            return atlas != nullptr;

        ReleaseAll();
        device = current;
        if (!device)
            return false;

        IDirect3DSurface9* target = nullptr;
        D3DSURFACE_DESC desc{};
        if (SUCCEEDED(device->GetRenderTarget(0, &target)))
        {
            target->GetDesc(&desc);
            target->Release();
        }

        // The marker compare below is written for 32-bit pixels, anything else keeps the stock path
        if ((desc.Format != D3DFMT_X8R8G8B8 && desc.Format != D3DFMT_A8R8G8B8) ||
            FAILED(device->CreateRenderTarget(AtlasW, AtlasH, desc.Format, D3DMULTISAMPLE_NONE, 0, FALSE, &atlas, nullptr)) ||
            FAILED(device->CreateOffscreenPlainSurface(AtlasW, AtlasH, desc.Format, D3DPOOL_SYSTEMMEM, &atlasCopy, nullptr)))
        {
            static bool warned = false;
            if (!warned)
                spdlog::warn("HitTest: render target format {} not handled, stock hit testing", static_cast<int>(desc.Format));
            warned = true;
            ReleaseAll();
            device = current;
            return false;
        }

        targetFormat = desc.Format;
        spdlog::info("HitTest: atlas {}x{} created on device {:08X}, render target {}x{} format {}",
            AtlasW, AtlasH, reinterpret_cast<uintptr_t>(device), desc.Width, desc.Height, static_cast<int>(desc.Format));
        return true;
    }

    RECT HitRect(uint8_t* self, IDirect3DSurface9* target)
    {
        auto viewport = *reinterpret_cast<uint8_t**>(*reinterpret_cast<uint8_t**>(self + RenDev) + LockedViewport);
        auto x = *reinterpret_cast<int*>(viewport + HitX);
        auto y = *reinterpret_cast<int*>(viewport + HitX + 4);

        D3DSURFACE_DESC desc{};
        target->GetDesc(&desc);

        RECT rect{ x, y, x + (std::min)(*reinterpret_cast<int*>(viewport + HitX + 8), HitMax), y + (std::min)(*reinterpret_cast<int*>(viewport + HitX + 12), HitMax) };
        RECT bounds{ 0, 0, static_cast<LONG>(desc.Width), static_cast<LONG>(desc.Height) };
        IntersectRect(&rect, &rect, &bounds);
        return rect;
    }

    RECT TileRect(int tile, const RECT& rect)
    {
        LONG x = (tile % (AtlasW / HitMax)) * HitMax;
        LONG y = (tile / (AtlasW / HitMax)) * HitMax;
        return { x, y, x + rect.right - rect.left, y + rect.bottom - rect.top };
    }

    // The one read back. Replays stock PopHit per recorded proxy, in order
    void Flush(uint8_t* self)
    {
        if (pending.empty())
            return;

        D3DLOCKED_RECT locked{};
        bool readable = SUCCEEDED(device->GetRenderTargetData(atlas, atlasCopy)) &&
                        SUCCEEDED(atlasCopy->LockRect(&locked, nullptr, D3DLOCK_READONLY));

        auto hitSize = *reinterpret_cast<int**>(self + HitSize);

        for (auto& p : pending)
        {
            bool  hit   = false;
            DWORD color = 0xFF000000;   // stock's initial FColor (0,0,0,255)

            if (readable && p.tile >= 0)
            {
                RECT tile = TileRect(p.tile, p.rect);
                for (LONG y = tile.top; y < tile.bottom && !hit; y++)
                {
                    auto row = reinterpret_cast<DWORD*>(static_cast<uint8_t*>(locked.pBits) + y * locked.Pitch);
                    for (LONG x = tile.left; x < tile.right; x++)
                    {
                        // ColorFill writes alpha 0; the proxy's own alpha is not a hit
                        if (((row[x] ^ IgnorePix) & 0x00FFFFFF) == 0)
                            continue;

                        hit = true;
                        color = 0xFF000000 | (row[x] & 0x00FFFFFF);
                        break;
                    }
                }
            }

            if (hit)
                frameHits++;
            if (!hit && !p.force)
                continue;

            auto stack = snapshots.data() + p.offset;
            *reinterpret_cast<DWORD*>(stack + p.num - p.count + 8) = color;

            if (hitSize && p.num <= *hitSize)
            {
                *reinterpret_cast<int*>(self + HitCount) = p.num;
                memcpy(*reinterpret_cast<uint8_t**>(self + HitData), stack, p.num);
            }
            else
                *reinterpret_cast<int*>(self + HitCount) = 0;
        }

        if (readable)
            atlasCopy->UnlockRect();
        else
            spdlog::warn("HitTest: atlas read back failed, {} proxies scored as misses", pending.size());

        pending.clear();
        snapshots.clear();
    }

    void __fastcall PushHit(uint8_t* self, void*, const uint8_t* data, int count)
    {
        if (!Active() || !Acquire(self))
            return shPushHit.thiscall<void>(self, data, count);

        framePushes++;
        auto stack = reinterpret_cast<TArray*>(self + HitStack);
        auto index = TArrayAdd(stack, nullptr, count);
        memcpy(stack->Data + index, data, count);

        if (depth >= static_cast<int>(saves.size()))
            saves.emplace_back();
        auto& save = saves[depth++];
        save.ok = false;
        save.rect = {};

        IDirect3DSurface9* target = nullptr;
        if (FAILED(device->GetRenderTarget(0, &target)))
            return;

        save.rect = HitRect(self, target);
        RECT local{ 0, 0, save.rect.right - save.rect.left, save.rect.bottom - save.rect.top };

        if (!IsRectEmpty(&save.rect))
        {
            // Only an enclosing proxy looks at these pixels again, so the save/restore is only
            // paid for nested ones
            if (depth > 1)
            {
                if (!save.surface)
                    device->CreateRenderTarget(HitMax, HitMax, targetFormat, D3DMULTISAMPLE_NONE, 0, FALSE, &save.surface, nullptr);
                if (save.surface)
                    save.ok = SUCCEEDED(device->StretchRect(target, &save.rect, save.surface, &local, D3DTEXF_NONE));
            }

            device->ColorFill(target, &save.rect, IgnorePix);

            // Nothing outside the rect is read in a hit frame. The rect is set on every push
            // because SetRenderTarget resets it
            if (depth == 1)
                device->SetRenderState(D3DRS_SCISSORTESTENABLE, TRUE);
            device->SetScissorRect(&save.rect);
        }

        target->Release();
    }

    void __fastcall PopHit(uint8_t* self, void*, int count, int force, int skip)
    {
        if (!Active() || !Acquire(self))
            return shPopHit.thiscall<void>(self, count, force, skip);

        framePops++;
        auto stack = reinterpret_cast<TArray*>(self + HitStack);
        Pending p{ {}, -1, 0, stack->Num, count, force };

        IDirect3DSurface9* target = nullptr;
        if (depth > 0 && SUCCEEDED(device->GetRenderTarget(0, &target)))
        {
            auto& save = saves[depth - 1];
            RECT local{ 0, 0, save.rect.right - save.rect.left, save.rect.bottom - save.rect.top };

            if (!IsRectEmpty(&save.rect) && !skip)
            {
                if (static_cast<int>(pending.size()) == Tiles)
                    Flush(self);

                p.rect = save.rect;
                p.tile = static_cast<int>(pending.size());
                RECT tile = TileRect(p.tile, save.rect);
                if (FAILED(device->StretchRect(target, &save.rect, atlas, &tile, D3DTEXF_NONE)))
                    p.tile = -1;
            }

            if (save.ok)
                device->StretchRect(save.surface, &local, target, &save.rect, D3DTEXF_NONE);

            target->Release();
        }
        if (depth > 0 && --depth == 0)
            device->SetRenderState(D3DRS_SCISSORTESTENABLE, FALSE);

        // SCCT's third argument: stock restores the pixels and removes the entry, but records nothing
        if (!skip)
        {
            p.offset = snapshots.size();
            snapshots.insert(snapshots.end(), stack->Data, stack->Data + stack->Num);
            pending.push_back(p);
        }

        TArrayRemove(stack, nullptr, stack->Num - count, count, 1);
    }

    // RenDev slot 59: publishes *HitSize = HitCount, so the read back lands before it
    void __fastcall Unlock(void* self, void*, uint8_t* renderInterface)
    {
        if (Active() && device && (framePushes || !pending.empty()))
        {
            const DWORD t0 = GetTickCount();
            Flush(renderInterface);
            spdlog::info("HitTest: hit frame - {} pushes, {} pops, {} hits, HitCount {}, read back {} ms",
                framePushes, framePops, frameHits, *reinterpret_cast<int*>(renderInterface + HitCount), GetTickCount() - t0);
        }
        framePushes = framePops = frameHits = 0;

        shUnlock.thiscall<void>(self, renderInterface);
    }

    int __fastcall SetRes(void* self, void*, void* viewport, int newX, int newY, int fullscreen, int colorBytes)
    {
        ReleaseAll();
        return shSetRes.thiscall<int>(self, viewport, newX, newY, fullscreen, colorBytes);
    }
}

bool EditorLaunchRequested();

FEATURE(PreInit, HitTest)
{
    if (!EditorLaunchRequested())
        return;

    if (!kFastHitTest)
    {
        spdlog::info("HitTest: stock hit testing (kFastHitTest = false)");
        return;
    }

    auto pushHit    = hook::pattern("83 EC 0C 53 55 8B E9 8B 85 A4 01 00 00");
    auto popHit     = hook::pattern("83 EC 20 53 55 56 8B E9 8B 85 A4 01 00 00");
    auto unlock     = hook::pattern("56 8B F1 8B 4C 24 08 8B 81 40 03 00 00");
    auto setRes     = hook::pattern("A1 ? ? ? ? 81 EC 80 00 00 00 85 C0");
    auto arrayAdd   = hook::pattern("8B 44 24 04 56 8B F1 57 8B 7E 04 8D 0C 07 3B 4E 08 89 4E 04 7E 29");
    auto popRemove  = hook::pattern("E8 ? ? ? ? 5F 5E 5D 5B 83 C4 20 C2 0C 00");
    if (setRes.size() != 1 || pushHit.size() != 1 || popHit.size() != 1 || unlock.size() != 1 ||
        arrayAdd.size() != 1 || popRemove.size() != 1)
    {
        spdlog::error("HitTest: pattern not found, not installed");
        return;
    }

    // FArray::Remove has byte-identical copies, so it is taken from PopHit's own call to it
    TArrayAdd    = reinterpret_cast<decltype(TArrayAdd)>(arrayAdd.get_first(0));
    TArrayRemove = reinterpret_cast<decltype(TArrayRemove)>(injector::GetBranchDestination(popRemove.get_first(0)).as_int());

    shPushHit = safetyhook::create_inline(pushHit.get_first(0), PushHit);
    shPopHit  = safetyhook::create_inline(popHit.get_first(0), PopHit);
    shUnlock  = safetyhook::create_inline(unlock.get_first(0), Unlock);
    shSetRes  = safetyhook::create_inline(setRes.get_first(0), SetRes);

    if (!shPushHit || !shPopHit || !shUnlock || !shSetRes)
    {
        spdlog::error("HitTest: hooks push {} pop {} unlock {} setres {}, not installed", !!shPushHit, !!shPopHit, !!shUnlock, !!shSetRes);
        shPushHit = {};
        shPopHit  = {};
        shUnlock  = {};
        shSetRes  = {};
        return;
    }

    spdlog::info("HitTest: hit testing batched through an atlas, one read back per hit frame (editor only)");
}
