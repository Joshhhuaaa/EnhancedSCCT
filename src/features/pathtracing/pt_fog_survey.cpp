#include "stdafx.h"
#include "config.hpp"
#include "pt_fog_survey.hpp"
#include "pt_material.hpp"
#include "scct_globals.hpp"
#include "ue_reflect.hpp"

#include <d3d9.h>
#include <array>
#include <map>
#include <set>
#include <tuple>
#include <utility>

// Test setting (Graphics.PathTracingFogSurvey): lists the level's blended draws, the game's own fog sheets, light beams,
// mist sprites and the like among them, by material, material class, render interface slot, pass and blend. What the
// volumetric fog stands in for is picked from this list.
// The material a draw is for: the render interface draws a material through one virtual per material class (glass 35,
// water 24, reflection 30, particle 32, glow 34, basic 41 among them), which takes the material as its first argument. A
// mid hook at each of those slots' entry keeps the last material it was given; the draws inside it are counted under
// that material.

namespace
{
    Config::Value bPtFogSurvey("Graphics", "PathTracingFogSurvey", 0);

    constexpr int FirstSlot = 18, LastSlot = 49;

    struct Recent
    {
        const void* material = nullptr;
        int slot = -1;
    };
    Recent recent;
    std::vector<SafetyHookMid> hooks;

    // One recorder per slot, so each knows its slot
    template <int Slot>
    void Record(SafetyHookContext& ctx)
    {
        recent = { *reinterpret_cast<const void* const*>(ctx.esp + 4), Slot };
    }
    template <int... I>
    constexpr auto Recorders(std::integer_sequence<int, I...>)
    {
        return std::array<void (*)(SafetyHookContext&), sizeof...(I)>{ &Record<FirstSlot + I>... };
    }
    constexpr auto recorders = Recorders(std::make_integer_sequence<int, LastSlot - FirstSlot + 1>{});

    struct Key
    {
        std::string material, type;
        int slot;
        bool translucentPass;
        bool alphaBlend;
        uint32_t src, dst;
        auto operator<=>(const Key&) const = default;
    };
    struct Count
    {
        uint32_t draws = 0;
        uint64_t primitives = 0;
        uint32_t seen = 0;      // in the camera's view (not the level survey)
    };
    std::map<Key, Count> counts;
    bool logged = false;

    std::string NameOf(int index)
    {
        const char* text = index > 0 ? scct::NameAnsi(index) : nullptr;
        return text && scct::IsReadable(text, 1) ? std::string(text) : std::string{};
    }

    // A material object's name and its class's name, empty when it is not one
    bool Describe(const void* object, std::string& name, std::string& type)
    {
        static const ue::UClass* material = ue::FindClass("Engine.Material");
        if (!object || !material || !scct::IsReadable(object, 0x28))
            return false;
        const auto ref = ue::Reference(object);
        if (!ref.address || !ref.type || !ue::IsA(object, material))
            return false;
        name = NameOf(ref.name);
        type = NameOf(ue::Reference(ref.type).name);
        return true;
    }

    const char* BlendName(uint32_t b)
    {
        switch (b)
        {
        case D3DBLEND_ZERO: return "ZERO";
        case D3DBLEND_ONE: return "ONE";
        case D3DBLEND_SRCCOLOR: return "SRCCOLOR";
        case D3DBLEND_INVSRCCOLOR: return "INVSRCCOLOR";
        case D3DBLEND_SRCALPHA: return "SRCALPHA";
        case D3DBLEND_INVSRCALPHA: return "INVSRCALPHA";
        case D3DBLEND_DESTALPHA: return "DESTALPHA";
        case D3DBLEND_INVDESTALPHA: return "INVDESTALPHA";
        case D3DBLEND_DESTCOLOR: return "DESTCOLOR";
        case D3DBLEND_INVDESTCOLOR: return "INVDESTCOLOR";
        default: return "?";
        }
    }
}

bool pt::FogSurvey::Enabled()
{
    return bPtFogSurvey != 0;
}

void pt::FogSurvey::Install(const uintptr_t* vtable)
{
    if (!Enabled())
        return;
    // Slots the material capture hooks already (pt_material.cpp): their material is read from it
    constexpr int Hooked[] = { 24, 30, 32, 34, 35, 41 };
    std::set<uintptr_t> done;
    for (int slot = FirstSlot; slot <= LastSlot; ++slot)
    {
        if (std::find(std::begin(Hooked), std::end(Hooked), slot) != std::end(Hooked) || !scct::IsExeCode(vtable[slot]) ||
            !done.insert(vtable[slot]).second)
            continue;
        auto hook = safetyhook::create_mid(reinterpret_cast<void*>(vtable[slot]), recorders[slot - FirstSlot]);
        if (hook)
            hooks.push_back(std::move(hook));
        else
            spdlog::warn("PtFogSurvey: slot {} ({:08X}) not hooked", slot, vtable[slot]);
    }
    spdlog::info("PtFogSurvey: {} render interface slots hooked", hooks.size());
}

void pt::FogSurvey::OnDraw(const uint8_t* renderInterface, bool translucentPass, bool inView, uint32_t primitives,
                           bool alphaBlend, uint32_t src, uint32_t dst)
{
    if (!Enabled())
        return;
    // Opaque draws of the opaque pass are the world itself
    if (!translucentPass && (!alphaBlend || (src == D3DBLEND_ONE && dst == D3DBLEND_ZERO)))
        return;
    Key key{ {}, {}, -1, translucentPass, alphaBlend, src, dst };
    if (const void* active = pt::Material::ActiveObject(renderInterface))
    {
        Describe(active, key.material, key.type);
        key.slot = 0;   // one the material capture hooks
    }
    else if (Describe(recent.material, key.material, key.type))
        key.slot = recent.slot;
    auto& count = counts[key];
    ++count.draws;
    count.primitives += primitives;
    count.seen += inView;
}

void pt::FogSurvey::LevelChanged()
{
    counts.clear();
    logged = false;
}

void pt::FogSurvey::Report()
{
    if (!Enabled() || logged)
        return;
    logged = true;
    std::vector<std::pair<Key, Count>> rows(counts.begin(), counts.end());
    std::sort(rows.begin(), rows.end(), [](const auto& a, const auto& b)
        { return std::tie(a.first.type, a.first.material) < std::tie(b.first.type, b.first.material); });
    spdlog::info("PtFogSurvey: {} kinds of blended draws in the level (class | material | slot | pass | blend | draws | primitives | in view)",
        rows.size());
    for (const auto& [k, c] : rows)
        spdlog::info("PtFogSurvey: {} | {} | {} | {} | {} | {} | {} | {}", k.type.empty() ? "-" : k.type,
            k.material.empty() ? "-" : k.material, k.slot, k.translucentPass ? "translucent" : "opaque",
            k.alphaBlend ? std::format("{}/{}", BlendName(k.src), BlendName(k.dst)) : std::string("none"),
            c.draws, c.primitives, c.seen);
}
