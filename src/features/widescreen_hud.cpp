#include "stdafx.h"
#include "config.hpp"
#include "feature.hpp"
#include "scct_globals.hpp"
#include "widescreen_bink.hpp"

#include <cmath>
#include <d3d9.h>
#include <span>

// Magma lays every page out at 640x480 and stretches it over the viewport. Its drawers' page-to-clip
// scale and offset are pointed at our own, which keep the page 4:3 and centered; the originals are
// shared constants, so they are not written.

static constexpr bool bWidescreenHUD = true;

static Config::Value nXboxTeammateHUD("HUD", "XboxTeammateHUD", 0);

namespace
{
    uintptr_t g_renderer       = 0;   // magma's render state
    uintptr_t g_pageVTable     = 0;
    uintptr_t g_areaInstVTable = 0;   // type object of an area instance

    constexpr ptrdiff_t Page_Id          = 0x14;
    constexpr ptrdiff_t Element_Id       = 0x04;
    constexpr ptrdiff_t Element_Type     = 0x08;         // per-type object
    constexpr ptrdiff_t Element_Visible  = 0x18;         // bit 0
    constexpr size_t    Type_GetBounds   = 4;
    constexpr ptrdiff_t Type_Frame       = 0x04;         // current frame, read on every draw
    constexpr ptrdiff_t Type_Area        = 0x1C;         // area instance: the area it shows
    constexpr ptrdiff_t Type_Material    = 0x2C;         // image
    constexpr size_t    Type_ImageSize   = 0x34;
    constexpr ptrdiff_t Frame_Place      = 0x08;         // int16 x y, or left right top bottom
    constexpr ptrdiff_t Frame_TilingU    = 0x14;         // image, float
    constexpr size_t    Frame_ImageSize  = 0x24;

    // Renderer: depth of the position stack in the first byte, then 12-byte entries whose page
    // position (two int16) is at +8, so the top one's is at depth * 12.
    constexpr ptrdiff_t Renderer_Text    = 0x7C;         // per-child overrides that GetBounds clears
    constexpr ptrdiff_t Renderer_Font    = 0x80;
    constexpr ptrdiff_t Renderer_PageW   = 0x84;
    constexpr ptrdiff_t Renderer_PageH   = 0x86;
    constexpr ptrdiff_t Renderer_Entry   = 12;

    constexpr ptrdiff_t Engine_Client    = 0x44;
    constexpr ptrdiff_t Client_Viewports = 0x2C;
    constexpr ptrdiff_t Viewport_SizeX   = 0x8C;
    constexpr ptrdiff_t Viewport_SizeY   = 0x90;
    constexpr ptrdiff_t Viewport_RenDev  = 0x60;
    constexpr ptrdiff_t RenDev_Device    = 0x4D3C;       // IDirect3DDevice9*

    constexpr ptrdiff_t Stack_CursorX          = 0x40;
    constexpr ptrdiff_t Stack_CursorXUnclamped = 0x44;
    constexpr ptrdiff_t Stack_ImageLeft        = 0x44;
    constexpr ptrdiff_t Stack_ImageRight       = 0x46;
    constexpr ptrdiff_t Stack_ViewportResX     = 0x08;   // Clamp's third argument
    constexpr ptrdiff_t Stack_CursorXAtCall    = 0x4C;   // [ESP+40] under Clamp's three arguments
    constexpr ptrdiff_t Stack_ScopeWidth       = 0x68;
    constexpr ptrdiff_t Stack_ScopeHeight      = 0x6C;

    // Magma names every element by the CRC-32 of its name in the .mgm
    constexpr uint32_t Crc32(std::string_view text)
    {
        uint32_t crc = 0xFFFFFFFF;
        for (char c : text)
        {
            crc ^= static_cast<uint8_t>(c);
            for (int bit = 0; bit < 8; ++bit)
                crc = (crc >> 1) ^ (0xEDB88320u & (0u - (crc & 1)));
        }
        return ~crc;
    }

    static_assert(Crc32("P_hud") == 856462664 && Crc32("A_HUD") == 4163594736);

    enum class Anchor : uint8_t
    {
        Center,     // kept at 4:3 in the middle
        Fill,       // the same, but images that reach a side of the page reach the screen's
        Left,
        Right,
        Stretch,    // the stock mapping, page width onto screen width
        Spread,     // centered, with image edges outside the middle moving outward as the screen widens
        Split,      // each child decides; a child not listed goes by which half of the page it is in
        Frame,      // 4:3 picture over the whole page, with black sides and the rest kept at 4:3 unless the picture has sides
    };

    struct Rule
    {
        uint32_t id;
        Anchor   anchor;

        constexpr Rule(std::string_view name, Anchor anchor) : id(Crc32(name)), anchor(anchor) {}
    };

    // The goggles' vignette, lens ring and frame lines form one circle.
    // Uniform stretch keeps them on the same curve at every aspect ratio.
    constexpr Rule HudRules[] =
    {
        { "A_Goggles",              Anchor::Stretch },
        { "A_HUD",                  Anchor::Right },
        { "Slider_soundmeter",      Anchor::Right },
        { "A_Interact",             Anchor::Right },
        { "B_interact",             Anchor::Right },
        { "List_interaction",       Anchor::Right },
        { "A_Goals",                Anchor::Right },
        { "A_Notes",                Anchor::Right },
        { "A_missionMessage2lines", Anchor::Right },
        { "A_missionMessage4lines", Anchor::Right },
        { "A_missionMessage6lines", Anchor::Right },
        { "I_Alarms",               Anchor::Right },
        { "L_Alarms",               Anchor::Right },
        { "A_icon_coopaction",      Anchor::Right },
        { "A_Info_teamate",         Anchor::Right },
        { "I_Talking",              Anchor::Right },
        { "A_Communications",       Anchor::Left },
        { "A_timer",                Anchor::Left },
        { "A_Chat",                 Anchor::Left },
        { "TEMP_WorkInProgress",    Anchor::Left },
    };

    constexpr Rule SniperRules[] =
    {
        { "AInst_Life",             Anchor::Right },
        { "A_timer",                Anchor::Left },
        { "A_Chat",                 Anchor::Left },
    };

    constexpr Rule CameraRules[] =
    {
        { "A_noise",                Anchor::Stretch },
        { "A_goggles",              Anchor::Stretch },
        { "A_timer",                Anchor::Left },
        { "A_Communications",       Anchor::Left },
        { "A_Chat",                 Anchor::Left },
        { "panel",                  Anchor::Left },
        { "panel_right",            Anchor::Right },
    };

    constexpr Rule EevRules[] =
    {
        { "A_goggles",              Anchor::Stretch },
        { "A_timer",                Anchor::Left },
        { "A_Communications",       Anchor::Left },
        { "panel",                  Anchor::Left },
        { "panel_right",            Anchor::Right },
    };

    // Saving and shader caching stretch the bar to the screen edges.
    // Loading shows the menu frame and keeps the page 4:3, unless Widescreen Menus draws the frame's sides.
    constexpr Rule SavingRules[] =
    {
        { "Back",                   Anchor::Frame },
    };

    constexpr Rule ComputerRules[] =
    {
        { "A_goggles",              Anchor::Stretch },
        { "A_timer",                Anchor::Left },
        { "A_Communications",       Anchor::Left },
        { "A_Chat",                 Anchor::Left },
        { "panel",                  Anchor::Left },
        { "panel_right",            Anchor::Right },
    };

    constexpr Rule CamControlRules[] =
    {
        { "A_noise",                Anchor::Stretch },
        { "A_Communications",       Anchor::Left },
    };

    constexpr Rule ReviewRules[] =
    {
        { "A_goggles",              Anchor::Stretch },
        { "A_goggles1",             Anchor::Stretch },
        { "A_Chat",                 Anchor::Left },
        { "panel",                  Anchor::Left },
    };

    constexpr Rule OpsatRules[] =
    {
        { "A_goggles",              Anchor::Stretch },
        { "panel",                  Anchor::Left },
        { "panel_right",            Anchor::Right },
    };

    struct PageRules
    {
        uint32_t              id;
        std::span<const Rule> rules;
        Anchor                others;

        constexpr PageRules(std::string_view name, std::span<const Rule> rules, Anchor others = Anchor::Fill)
            : id(Crc32(name)), rules(rules), others(others) {}
    };

    // Unlisted pages stay 4:3 with nothing pulled into the side margins.
    // Interactive pages move as a whole. Their buttons are hit-tested in page units,
    // so the cursor uses the same offset while the page is open.
    constexpr PageRules Pages[] =
    {
        { "P_hud",                HudRules },
        { "P_hudCoop",            HudRules },
        { "P_Sniper",             SniperRules },
        { "P_Camera",             CameraRules },
        { "P_opticcable",         CameraRules },
        { "P_EEV",                EevRules, Anchor::Spread },
        { "P_endmission",         {} },
        { "P_FadeBlack",          {} },
        { "P_Opsat",              OpsatRules },
        { "P_Goals",              OpsatRules },
        { "P_Notes",              OpsatRules },
        { "P_Datas",              OpsatRules },
        { "P_Map",                OpsatRules },
        { "P_Equipment",          OpsatRules },
        { "P_QuickInventory_pc",  {}, Anchor::Right },
        { "P_Computer",           ComputerRules },
        { "P_CamControl",         CamControlRules },
        { "P_Progress",           {} },
        { "P_MsgBox",             {} },
        { "P_MsgBox_Training",    {} },
        { "P_MsgBox_Training2",   {} },
        { "P_OptionPopup",        {} },
        { "P_ObjectiveReview",    ReviewRules },
        { "P_MissionStatistics",  ReviewRules },
        { "P_OverallAchievement", ReviewRules },
        { "P_SavingScreen",       SavingRules },
        { "P_SavingScreen1",      SavingRules },
    };

    // Xbox Live and System Link show the teammate's panel and its two icons at the bottom left. PC's
    // margins differ and its timer sits there, so the panel goes on PC's left margin, above the timer.
    struct TeammatePlace
    {
        uint32_t id;
        size_t   count;
        int16_t  stock[4];
        int16_t  xbox[4];
    };

    constexpr uint32_t P_hudCoop = Crc32("P_hudCoop");

    constexpr TeammatePlace TeammatePlaces[] =
    {
        { Crc32("A_Info_teamate"),    2, { 385, -363 },        { -18, -8 } },
        { Crc32("A_icon_coopaction"), 2, { 390, 67 },          { 225, 422 } },
        { Crc32("I_Talking"),         4, { 394, 420, 52, 65 }, { 223, 249, 407, 420 } },
    };

    // Xbox's teammate bar repeats hud_stealthbar_scroll, 30.25 segments over 138 units. hud_PC.mgm carries the
    // material on a hidden image, I_TeammateLifeXbox. The game sizes meter_life from fond_life's width but
    // never touches its tiling, so the segments are kept at Xbox's spacing here.
    constexpr uint32_t A_Info_teamate  = Crc32("A_Info_teamate");
    constexpr uint32_t FondLife        = Crc32("fond_life");
    constexpr uint32_t MeterLife       = Crc32("meter_life");
    constexpr uint32_t XboxBarMaterial = Crc32("I_TeammateLifeXbox");
    constexpr int16_t  StockBar[2]     = { 45, 230 };
    constexpr int16_t  XboxBar[2]      = { 62, 212 };   // Xbox's inset from the panel's inner edges
    constexpr float    XboxSegmentsPerUnit = 30.25f / 138.0f;

    using FindChild_t = uint8_t*(__thiscall*)(void* page, uint32_t id);
    FindChild_t g_findChild = nullptr;
    bool g_teammateWarned = false;

    // Keep enough slack to avoid pulling a one-unit page border into a panel
    constexpr int EdgeSlack = 2;

    // Keep image edges this close to the page center fixed during spread.
    // The EEV reticle reaches 150 units from the center.
    constexpr int SpreadKeep = 150;
    constexpr int MinFillWidth = 8;

    float g_widthScale = 2.0f / 640.0f;   // page units to clip space
    float g_textScale  = 2.0f;            // the same, before the font divides it by the page width
    float g_offset     = 1.0f;            // clip X = page X * scale - offset
    float g_loadBarScale = 1.0f / 640.0f; // viewport pixels per load-bar unit, over the viewport width
    float g_loadBarLeft  = 56.0f;

    struct Layout
    {
        int   pageW = 640;
        int   pageH = 480;
        int   viewW = 0;
        int   viewH = 0;
        bool  wide  = false;
        float scale = 2.0f / 640.0f;      // 4:3 page units to clip space
        float side  = 0.0f;               // page units between the 4:3 page and each side of the screen
    } g_layout;

    struct DrawState
    {
        const PageRules* page    = nullptr;
        bool             decided = false;
        bool             split   = false;
        bool             framed  = false;
    } g_draw;

    bool g_fill = false;

    // Only change this while the scope page is up. The blur also affects the screen behind the computers.
    // Pages are drawn after the blur, so this remains from the previous frame.
    constexpr uint32_t ScopePage = Crc32("P_Sniper");
    bool g_scopeDrawn = false;
    bool g_scopeUp    = false;
    bool g_spread = false;

    // The cursor is drawn after the pages, it takes the shift of an interactive page moved as a whole
    Anchor g_cursorAnchor = Anchor::Center;
    float  g_cursorShift  = 0.0f;

    SafetyHookInline g_drawChildren{};
    SafetyHookInline g_elementDraw{};
    SafetyHookMid    g_imageRect{};
    SafetyHookMid    g_cursorClampX{};
    SafetyHookMid    g_cursorToViewport{};
    SafetyHookInline g_cursorDraw{};
    SafetyHookMid    g_scopeBlur{};
    SafetyHookMid    g_loadBar{};

    bool WriteDword(uintptr_t at, uint32_t value)
    {
        auto target = reinterpret_cast<void*>(at);

        DWORD previous = 0;
        if (!VirtualProtect(target, sizeof(value), PAGE_EXECUTE_READWRITE, &previous))
            return false;

        *reinterpret_cast<uint32_t*>(at) = value;

        VirtualProtect(target, sizeof(value), previous, &previous);
        FlushInstructionCache(GetCurrentProcess(), target, sizeof(value));
        return true;
    }

    template <typename T>
    T& At(void* base, ptrdiff_t offset)
    {
        return *reinterpret_cast<T*>(static_cast<uint8_t*>(base) + offset);
    }

    uint8_t* Renderer()
    {
        return *reinterpret_cast<uint8_t**>(g_renderer);
    }

    uint8_t* Viewport()
    {
        auto engine = static_cast<uint8_t*>(scct::GEngine);
        if (!engine || !scct::IsReadable(engine + Engine_Client, sizeof(void*)))
            return nullptr;

        auto client = At<uint8_t*>(engine, Engine_Client);
        if (!client || !scct::IsReadable(client + Client_Viewports, sizeof(void*)))
            return nullptr;

        auto viewports = At<uint8_t**>(client, Client_Viewports);
        if (!viewports || !scct::IsReadable(viewports, sizeof(void*)))
            return nullptr;

        auto viewport = viewports[0];
        if (!viewport || !scct::IsReadable(viewport, Viewport_SizeY + sizeof(int32_t)))
            return nullptr;

        return viewport;
    }

    bool ViewportSize(int& width, int& height)
    {
        auto viewport = Viewport();
        if (!viewport)
            return false;

        width  = At<int32_t>(viewport, Viewport_SizeX);
        height = At<int32_t>(viewport, Viewport_SizeY);
        return width > 0 && height > 0;
    }

    void UpdateLayout()
    {
        int viewW = 0, viewH = 0;
        auto renderer = Renderer();
        if (!renderer || !ViewportSize(viewW, viewH))
            return;

        int pageW = At<int16_t>(renderer, Renderer_PageW);
        int pageH = At<int16_t>(renderer, Renderer_PageH);
        if (pageW <= 0 || pageH <= 0)
            return;

        if (viewW == g_layout.viewW && viewH == g_layout.viewH && pageW == g_layout.pageW && pageH == g_layout.pageH)
            return;

        // Narrower than the page's own shape is left as it was
        double shownW = static_cast<double>(pageH) * viewW / viewH;
        bool wide = shownW > pageW + 0.5;

        g_layout = { pageW, pageH, viewW, viewH, wide,
                     static_cast<float>(wide ? 2.0 / shownW : 2.0 / pageW),
                     static_cast<float>(wide ? (shownW - pageW) / 2.0 : 0.0) };

        spdlog::info("WidescreenHUD: {}x{}, page {}x{} shown {:.1f} wide, {:.1f} page units to each side",
            viewW, viewH, pageW, pageH, wide ? shownW : static_cast<double>(pageW), g_layout.side);
    }

    float Shift(Anchor anchor)
    {
        return anchor == Anchor::Left ? -g_layout.side : anchor == Anchor::Right ? g_layout.side : 0.0f;
    }

    void Apply(Anchor anchor)
    {
        const auto& l = g_layout;

        if (!l.wide || anchor == Anchor::Stretch)
        {
            g_widthScale = 2.0f / l.pageW;
            g_textScale  = 2.0f;
            g_offset     = 1.0f;
            g_fill       = false;
            g_spread     = false;
            return;
        }

        g_widthScale = l.scale;
        g_textScale  = l.scale * l.pageW;
        g_offset     = (l.pageW * 0.5f - Shift(anchor)) * l.scale;
        g_fill       = anchor == Anchor::Fill;
        g_spread     = anchor == Anchor::Spread;
    }

    // The menu loading picture is drawn once over whatever the last frame left, which the page used
    // to cover edge to edge
    constexpr uint32_t BlackSidesPage = Crc32("P_LoadingScreen");

    constexpr uint32_t LoadingArt       = Crc32("I_MapView_1");
    constexpr uint32_t MenuLoadingArt   = Crc32("Menu_loading_1");   // the texture's name, as the game loads it
    constexpr uint32_t LoadingSides[]   = { Crc32("I_MapView_left_widescreen"), Crc32("I_MapView_right_widescreen") };
    constexpr uint32_t FrameSides[]     = { Crc32("left_widescreen"), Crc32("right_widescreen") };   // system_PC A_Back_video
    constexpr ptrdiff_t Texture_Id      = 0x04;
    bool g_loadingMenuArt = false;

    void ClearSides()
    {
        auto viewport = Viewport();
        if (!viewport || !g_layout.wide)
            return;

        auto renDev = At<uint8_t*>(viewport, Viewport_RenDev);
        if (!renDev || !scct::IsReadable(renDev + RenDev_Device, sizeof(void*)))
            return;

        auto device = At<IDirect3DDevice9*>(renDev, RenDev_Device);
        if (!device)
            return;

        LONG width = g_layout.viewW, height = g_layout.viewH;
        LONG side  = static_cast<LONG>((width - height * 4.0 / 3.0) / 2.0);
        if (side <= 0)
            return;

        D3DRECT sides[] = { { 0, 0, side, height }, { width - side, 0, width, height } };
        device->Clear(2, sides, D3DCLEAR_TARGET, D3DCOLOR_XRGB(0, 0, 0), 1.0f, 0);
    }

    const PageRules* FindPage(uint32_t id)
    {
        for (const auto& page : Pages)
            if (page.id == id)
                return &page;
        return nullptr;
    }

    bool FindRule(const PageRules& page, uint32_t id, Anchor& anchor)
    {
        for (const auto& rule : page.rules)
        {
            if (rule.id == id)
            {
                anchor = rule.anchor;
                return true;
            }
        }
        return false;
    }

    // By the element's page X extent as the engine measures it, relative to the element it is in
    Anchor ByHalf(uint8_t* element)
    {
        auto type = At<void*>(element, Element_Type);
        auto renderer = Renderer();
        if (!type || !renderer)
            return Anchor::Fill;

        int16_t rect[4] = { INT16_MAX, INT16_MIN, INT16_MAX, INT16_MIN };   // left, right, top, bottom

        auto text = At<uint32_t>(renderer, Renderer_Text);
        auto font = At<uint32_t>(renderer, Renderer_Font);
        using GetBounds_t = int16_t*(__thiscall*)(void* self, int16_t* rect);
        (*static_cast<GetBounds_t**>(type))[Type_GetBounds](type, rect);
        At<uint32_t>(renderer, Renderer_Text) = text;
        At<uint32_t>(renderer, Renderer_Font) = font;

        if (rect[0] == INT16_MAX)
            return Anchor::Fill;

        uint8_t depth = renderer[0];
        int parentX = depth ? At<int16_t>(renderer, depth * Renderer_Entry) : 0;

        int left  = std::min(rect[0], rect[1]) + parentX;
        int right = std::max(rect[0], rect[1]) + parentX;
        int half  = g_layout.pageW / 2;

        if (left <= EdgeSlack && right >= g_layout.pageW - EdgeSlack)
            return At<uintptr_t>(type, 0) == g_areaInstVTable ? Anchor::Split : Anchor::Fill;
        if (right <= half + EdgeSlack)
            return Anchor::Left;
        if (left >= half - EdgeSlack)
            return Anchor::Right;
        return Anchor::Fill;
    }

    bool IsTeammatePlace(uint32_t id)
    {
        return std::any_of(std::begin(TeammatePlaces), std::end(TeammatePlaces), [id](const auto& place) { return place.id == id; });
    }

    uint8_t* TypeOf(uint8_t* element)
    {
        auto type = element ? At<uint8_t*>(element, Element_Type) : nullptr;
        return type && scct::IsReadable(type, Type_ImageSize) ? type : nullptr;
    }

    uint8_t* FrameOf(uint8_t* type)
    {
        auto frame = type ? At<uint8_t*>(type, Type_Frame) : nullptr;
        return frame && scct::IsReadable(frame, Frame_ImageSize) ? frame : nullptr;
    }

    // The quit-to-menu loading screen is the same page showing full key art, which the frame sides do not continue
    void CheckLoadingArt(uint8_t* page)
    {
        auto art     = TypeOf(g_findChild(page, LoadingArt));
        auto texture = art ? At<uint8_t*>(art, Type_Material) : nullptr;
        bool menuArt = texture && scct::IsReadable(texture, Texture_Id + sizeof(uint32_t)) &&
                       At<uint32_t>(texture, Texture_Id) == MenuLoadingArt;

        if (menuArt != g_loadingMenuArt)
        {
            g_loadingMenuArt = menuArt;
            spdlog::info("WidescreenHUD: loading screen shows the {} art, frame sides {}", menuArt ? "menu" : "map", menuArt ? "hidden" : "shown");
        }
    }

    // The side images that continue the 4:3 menu frame and loading art follow the Widescreen Menus setting,
    // like the menu movies' sides
    bool SkipSide(uint32_t id)
    {
        bool loading = std::find(std::begin(LoadingSides), std::end(LoadingSides), id) != std::end(LoadingSides);
        bool frame   = std::find(std::begin(FrameSides), std::end(FrameSides), id) != std::end(FrameSides);
        return (loading || frame) && (!WidescreenBink_Enabled() || (loading && g_loadingMenuArt));
    }

    void XboxTeammateBar(uint8_t* page)
    {
        auto material = TypeOf(g_findChild(page, XboxBarMaterial));
        auto instance = TypeOf(g_findChild(page, A_Info_teamate));
        auto area     = instance ? At<uint8_t*>(instance, Type_Area) : nullptr;
        auto fond     = area ? TypeOf(g_findChild(area, FondLife)) : nullptr;
        auto meter    = area ? TypeOf(g_findChild(area, MeterLife)) : nullptr;
        auto fondFrame  = FrameOf(fond);
        auto meterFrame = FrameOf(meter);
        if (!material || !fondFrame || !meterFrame)
            return;

        auto fondX  = reinterpret_cast<int16_t*>(fondFrame + Frame_Place);
        auto meterX = reinterpret_cast<int16_t*>(meterFrame + Frame_Place);
        if (std::equal(fondX, fondX + 2, StockBar))
            std::copy_n(XboxBar, 2, fondX);
        if (meterX[0] == StockBar[0])
            meterX[0] = XboxBar[0] + 1;

        if (!std::equal(fondX, fondX + 2, XboxBar) || meterX[0] != XboxBar[0] + 1)
        {
            if (!g_teammateWarned)
                spdlog::error("WidescreenHUD: teammate life bar is not at its stock place, left as it is");
            g_teammateWarned = true;
            return;
        }

        At<void*>(fond, Type_Material)  = At<void*>(material, Type_Material);
        At<void*>(meter, Type_Material) = At<void*>(material, Type_Material);
        At<float>(fondFrame, Frame_TilingU)  = (XboxBar[1] - XboxBar[0]) * XboxSegmentsPerUnit;
        At<float>(meterFrame, Frame_TilingU) = std::max(meterX[1] - meterX[0], 0) * XboxSegmentsPerUnit;
    }

    // Checked before every draw, in case the page rebuilds its current frame from the keyframes
    void PlaceTeammate(uint8_t* page)
    {
        for (const auto& place : TeammatePlaces)
        {
            auto frame = FrameOf(TypeOf(g_findChild(page, place.id)));
            if (!frame)
                continue;

            auto values = reinterpret_cast<int16_t*>(frame + Frame_Place);
            if (std::equal(values, values + place.count, place.stock))
                std::copy_n(place.xbox, place.count, values);
            else if (!std::equal(values, values + place.count, place.xbox) && !g_teammateWarned)
            {
                g_teammateWarned = true;
                spdlog::error("WidescreenHUD: teammate panel element {:08X} is not at its stock place, left where it is", place.id);
            }
        }
    }

    void __fastcall DrawChildren_Hook(uint8_t* container)
    {
        if (At<uintptr_t>(container, 0) != g_pageVTable)
        {
            g_drawChildren.fastcall<void>(container);
            return;
        }

        UpdateLayout();

        auto saved = g_draw;
        g_draw = { FindPage(At<uint32_t>(container, Page_Id)), false, false, false };
        g_scopeDrawn = g_scopeDrawn || At<uint32_t>(container, Page_Id) == ScopePage;

        if (At<uint32_t>(container, Page_Id) == BlackSidesPage)
        {
            ClearSides();
            CheckLoadingArt(container);
        }
        if (nXboxTeammateHUD && At<uint32_t>(container, Page_Id) == P_hudCoop)
            PlaceTeammate(container);
        if (nXboxTeammateHUD == 2 && At<uint32_t>(container, Page_Id) == P_hudCoop)
            XboxTeammateBar(container);
        Apply(Anchor::Center);

        if (g_draw.page && (g_draw.page->others == Anchor::Left || g_draw.page->others == Anchor::Right))
            g_cursorAnchor = g_draw.page->others;

        g_drawChildren.fastcall<void>(container);

        g_draw = saved;
        Apply(Anchor::Center);
    }

    void __fastcall ElementDraw_Hook(uint8_t* element)
    {
        if (SkipSide(At<uint32_t>(element, Element_Id)))
            return;

        if (!g_draw.page || g_draw.decided || !g_layout.wide || !(At<uint8_t>(element, Element_Visible) & 1))
        {
            g_elementDraw.fastcall<void>(element);
            return;
        }

        Anchor anchor = g_draw.framed ? Anchor::Center : g_draw.page->others;
        if (!g_draw.framed && !FindRule(*g_draw.page, At<uint32_t>(element, Element_Id), anchor) && g_draw.split)
            anchor = ByHalf(element);
        if (nXboxTeammateHUD && g_draw.page->id == P_hudCoop && IsTeammatePlace(At<uint32_t>(element, Element_Id)))
            anchor = Anchor::Left;

        if (anchor == Anchor::Frame)
        {
            ClearSides();
            g_draw.framed = !WidescreenBink_Enabled();
            anchor = Anchor::Center;
        }

        if (anchor == Anchor::Split)
        {
            bool split = g_draw.split;
            g_draw.split = true;
            g_elementDraw.fastcall<void>(element);
            g_draw.split = split;
            return;
        }

        Apply(anchor);
        g_draw.decided = true;

        g_elementDraw.fastcall<void>(element);

        g_draw.decided = false;
        Apply(Anchor::Center);
    }

    void ImageRect_Hook(SafetyHookContext& ctx)
    {
        if (!g_fill && !g_spread)
            return;

        auto& first  = At<int16_t>(reinterpret_cast<void*>(ctx.esp), Stack_ImageLeft);
        auto& second = At<int16_t>(reinterpret_cast<void*>(ctx.esp), Stack_ImageRight);

        if (g_spread)
        {
            int half = g_layout.pageW / 2;
            int side = static_cast<int>(std::lround(g_layout.side));
            auto spread = [&](int16_t& x)
            {
                if (x < half - SpreadKeep)
                    x = static_cast<int16_t>(x - side);
                else if (x > half + SpreadKeep)
                    x = static_cast<int16_t>(x + side);
            };
            spread(first);
            spread(second);
            return;
        }

        int  pageW  = g_layout.pageW;
        int  lo     = std::min(first, second);
        int  hi     = std::max(first, second);
        bool mirror = first > second;

        if (hi - lo < MinFillWidth || hi <= EdgeSlack || lo >= pageW - EdgeSlack)
            return;

        int side = static_cast<int>(std::ceil(g_layout.side));
        if (lo <= EdgeSlack)
            lo = std::min(lo, -side);
        if (hi >= pageW - EdgeSlack)
            hi = std::max(hi, pageW + side);

        first  = static_cast<int16_t>(mirror ? hi : lo);
        second = static_cast<int16_t>(mirror ? lo : hi);
    }

    void CursorClampX_Hook(SafetyHookContext& ctx)
    {
        if (!g_layout.wide)
            return;

        int side  = static_cast<int>(g_layout.side);
        int shift = static_cast<int>(std::lround(g_cursorShift));
        int x = At<int32_t>(reinterpret_cast<void*>(ctx.esp), Stack_CursorXUnclamped);

        At<int16_t>(reinterpret_cast<void*>(ctx.esp), Stack_CursorX) =
            static_cast<int16_t>(std::clamp(x, -side - shift, g_layout.pageW + side - shift));
    }

    void CursorToViewport_Hook(SafetyHookContext& ctx)
    {
        if (!g_layout.wide)
            return;

        auto  stack = reinterpret_cast<void*>(ctx.esp);
        float resX  = At<float>(stack, Stack_ViewportResX);
        int   x     = At<int16_t>(stack, Stack_CursorXAtCall);

        At<float>(stack, 0) = resX * 0.5f * (1.0f + (x - g_layout.pageW * 0.5f + g_cursorShift) * g_layout.scale);
    }

    void ScopeBlur_Hook(SafetyHookContext& ctx)
    {
        auto stack  = reinterpret_cast<void*>(ctx.esp);
        auto width  = At<int32_t>(stack, Stack_ScopeWidth);
        auto height = At<int32_t>(stack, Stack_ScopeHeight);

        if (!g_scopeUp || !g_layout.wide || width <= 0 || height <= 0 || width * 3 <= height * 4)
            return;

        At<int32_t>(stack, Stack_ScopeWidth) = static_cast<int32_t>(std::lround(width * (width * 3.0) / (height * 4.0)));
    }

    void LoadBar_Hook(SafetyHookContext& ctx)
    {
        constexpr float PageW = 640.0f, PageH = 480.0f, Left = 56.0f;

        auto viewport = reinterpret_cast<void*>(ctx.esi);
        float width   = static_cast<float>(At<int32_t>(viewport, Viewport_SizeX));
        float height  = static_cast<float>(At<int32_t>(viewport, Viewport_SizeY));
        float shown   = height > 0.0f ? PageH * width / height : PageW;

        if (shown <= PageW)
        {
            g_loadBarScale = 1.0f / PageW;
            g_loadBarLeft  = Left;
            return;
        }

        g_loadBarScale = 1.0f / shown;
        g_loadBarLeft  = Left + (shown - PageW) * 0.5f;
    }

    void __fastcall CursorDraw_Hook(void* self, void*, void* position)
    {
        Apply(g_cursorAnchor);
        g_cursorShift = g_layout.wide ? Shift(g_cursorAnchor) : 0.0f;

        g_cursorDraw.thiscall<void>(self, position);

        g_cursorAnchor = Anchor::Center;
        Apply(Anchor::Center);

        g_scopeUp    = g_scopeDrawn;
        g_scopeDrawn = false;
    }
}

FEATURE(PreInit, WidescreenHUD)
{
    if (!bWidescreenHUD)
        return;

    auto widthReads   = hook::pattern("D9 05 ? ? ? ? A1 ? ? ? ? D8 C9 83 C4 08 83 C0 4C D9 5C 24 28 8B 4C 24 28 D9 05 ? ? ? ? D8 4C 24 10 D9 5C 24 2C");
    auto widthMove    = hook::pattern("A1 ? ? ? ? 83 C2 4C 89 02 89 4C 24 34");
    auto imageRect    = hook::pattern("0F 84 ? ? ? ? 0F BF 4C 24 44 0F BF 7C 24 46");
    auto imageOffset  = hook::pattern("D8 0D ? ? ? ? D8 25 ? ? ? ? D9 05 ? ? ? ? D8 88 ? ? ? ? D8 0D ? ? ? ? DE C1 D9 98 ? ? ? ? DB 44 24 28 89 54 24 28");
    auto textScale    = hook::pattern("D8 3D ? ? ? ? D9 5C 24 68 DB 44 24 6C");
    auto textOffsetA  = hook::pattern("D8 25 ? ? ? ? D9 44 24 24 D8 4C 24 68");
    auto textOffsetB  = hook::pattern("D8 25 ? ? ? ? D9 44 24 68 D8 4D 38 D8 0D ? ? ? ? 8B 7C 24 28 8B 74 24 14");
    auto drawChildren = hook::pattern("57 8B F9 F6 47 20 02 74 1D 8B 47 0C");
    auto elementDraw  = hook::pattern("57 8B F9 F6 47 18 01 74 62 8B 47 14");
    auto cursor       = hook::pattern("8B 86 98 03 00 00 F6 C4 04 0F 84 ? ? ? ? DB 44 24 10 8B 4C 24 18 51 55 D8 7C 24 20 51 DA 4C 24 50 D9 1C 24 E8 ? ? ? ? 8B 96 CC 03 00 00 D9 96 C8 03 00 00");
    auto cursorDraw   = hook::pattern("83 EC 18 56 8B F1 8B 4E 48 85 C9 74 78");
    auto scopeBlur    = hook::pattern("83 EC 60 56 8B F1 8B 8E A4 01 00 00");
    auto movieFill    = hook::pattern("7A 25 D9 05 ? ? ? ? D9 44 24 08 DA E9 DF E0");
    auto loadBar      = hook::pattern("DB 86 8C 00 00 00 8B 4F 4C 8B 11 6A 00 D8 0D ? ? ? ? 6A 00 DB 86 90 00 00 00 56 D8 0D ? ? ? ? D9 C1 D8 0D ? ? ? ? D9 5C 24 1C D9 C9");
    auto renderer     = hook::pattern("A1 ? ? ? ? 8B B0 80 00 00 00 85 F6");
    auto pageCtor     = hook::pattern("C7 06 ? ? ? ? 89 46 38 89 46 3C 89 46 40 89 46 48");
    auto areaInstCtor = hook::pattern("C7 06 ? ? ? ? 74 35 8B 47 04 3B C3 74 1C");
    auto findChild    = hook::pattern("8B 41 08 8B 49 0C 3B C1 56 74 13 8B 54 24 08 90 8B 30 39 56 04");

    for (auto pattern : { &widthReads, &widthMove, &imageRect, &imageOffset, &textScale, &textOffsetA, &textOffsetB,
                          &drawChildren, &elementDraw, &cursor, &cursorDraw, &scopeBlur, &movieFill, &loadBar,
                          &renderer, &pageCtor, &areaInstCtor, &findChild })
    {
        if (pattern->size() != 1)
        {
            spdlog::error("WidescreenHUD: pattern not found, not installed");
            return;
        }
    }

    auto at = [](hook::pattern& pattern, ptrdiff_t offset) { return reinterpret_cast<uintptr_t>(pattern.get_first(offset)); };

    // FLD / FMUL of the width scale, operand +2; the MOV's is at +1
    const uintptr_t widthScaleReads[] = { at(widthReads, 0), at(widthReads, 0x1B), at(imageOffset, 0), at(imageOffset, 0x0C) };
    const auto widthScaleMove = at(widthMove, 0);
    const auto imageOffsetAt  = at(imageOffset, 0x06);   // FSUB of the offset constant, operand +2
    const auto imageRectAt    = at(imageRect, 0x06);
    const auto textScaleAt    = at(textScale, 0);
    const uintptr_t textOffsets[] = { at(textOffsetA, 0), at(textOffsetB, 0) };
    const auto cursorClampX     = at(cursor, 0);
    const auto cursorToViewport = at(cursor, 0x25);
    const auto scopeBlurAt      = at(scopeBlur, 0x06);
    const auto movieFillAt      = at(movieFill, 0);   // 7A 25 -> EB 25: fitted even at 640x480, the size of every menu background
    const auto loadBarAt        = at(loadBar, 0);     // ESI = viewport
    const auto loadBarScale     = at(loadBar, 0x0D);
    const auto loadBarLeft      = at(loadBar, 0x24);

    // Every width read is of the same scale, and every offset subtraction of the same constant
    const auto widthScale = *reinterpret_cast<const uintptr_t*>(widthScaleMove + 1);
    const auto offsetConstant = *reinterpret_cast<const uintptr_t*>(imageOffsetAt + 2);
    bool expected = true;
    for (auto read : widthScaleReads)
        expected = expected && *reinterpret_cast<const uintptr_t*>(read + 2) == widthScale;
    for (auto sub : textOffsets)
        expected = expected && *reinterpret_cast<const uintptr_t*>(sub + 2) == offsetConstant;

    if (!expected)
    {
        spdlog::error("WidescreenHUD: unexpected operands at one of the patch sites, not installed");
        return;
    }

    g_renderer       = *renderer.get_first<uintptr_t>(1);
    g_pageVTable     = *pageCtor.get_first<uintptr_t>(2);
    g_areaInstVTable = *areaInstCtor.get_first<uintptr_t>(2);
    g_findChild      = reinterpret_cast<FindChild_t>(findChild.get_first(0));

    auto scale  = reinterpret_cast<uintptr_t>(&g_widthScale);
    auto text   = reinterpret_cast<uintptr_t>(&g_textScale);
    auto offset = reinterpret_cast<uintptr_t>(&g_offset);

    bool written = WriteDword(widthScaleMove + 1, scale) &&
                   WriteDword(imageOffsetAt + 2, offset) &&
                   WriteDword(textScaleAt + 2, text);
    for (auto read : widthScaleReads)
        written = written && WriteDword(read + 2, scale);
    for (auto sub : textOffsets)
        written = written && WriteDword(sub + 2, offset);
    written = written &&
              WriteDword(loadBarScale + 2, reinterpret_cast<uintptr_t>(&g_loadBarScale)) &&
              WriteDword(loadBarLeft + 2, reinterpret_cast<uintptr_t>(&g_loadBarLeft));
    if (written)
    {
        DWORD previous = 0;
        auto jump = reinterpret_cast<uint8_t*>(movieFillAt);
        written = VirtualProtect(jump, 1, PAGE_EXECUTE_READWRITE, &previous);
        if (written)
        {
            *jump = 0xEB;
            VirtualProtect(jump, 1, previous, &previous);
            FlushInstructionCache(GetCurrentProcess(), jump, 1);
        }
    }

    if (!written)
    {
        spdlog::error("WidescreenHUD: could not write the scale patch; it may be half applied");
        return;
    }

    g_drawChildren     = safetyhook::create_inline(drawChildren.get_first(0), reinterpret_cast<void*>(DrawChildren_Hook));
    g_elementDraw      = safetyhook::create_inline(elementDraw.get_first(0), reinterpret_cast<void*>(ElementDraw_Hook));
    g_imageRect        = safetyhook::create_mid(reinterpret_cast<void*>(imageRectAt), ImageRect_Hook);
    g_cursorClampX     = safetyhook::create_mid(reinterpret_cast<void*>(cursorClampX), CursorClampX_Hook);
    g_cursorToViewport = safetyhook::create_mid(reinterpret_cast<void*>(cursorToViewport), CursorToViewport_Hook);
    g_loadBar          = safetyhook::create_mid(reinterpret_cast<void*>(loadBarAt), LoadBar_Hook);
    g_scopeBlur        = safetyhook::create_mid(reinterpret_cast<void*>(scopeBlurAt), ScopeBlur_Hook);
    g_cursorDraw       = safetyhook::create_inline(cursorDraw.get_first(0), reinterpret_cast<void*>(CursorDraw_Hook));

    spdlog::info("WidescreenHUD: menus and HUD kept at 4:3, HUD boxes moved to the screen's sides");
    if (nXboxTeammateHUD)
        spdlog::info("WidescreenHUD: co-op teammate panel at the bottom left{}", nXboxTeammateHUD == 2 ? ", with Xbox's life bar" : "");
}
