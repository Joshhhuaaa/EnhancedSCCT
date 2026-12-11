#include "stdafx.h"
#include "enhanced_hdr.hpp"
#include "config.hpp"
#include "pathtracing/pathtracing.hpp"

// The Enhanced tab's HDR page: HDR on or off, the peak, the scene's and the HUD's brightness and the highlights of the
// path tracer's HDR output (pt_hdr_output.cpp). Its rows take effect on SAVE, as the rest of the settings do; while the
// page is on top the output shows them already, saved or not, with a box to set the peak by: a symbol at the signal's
// most on a field at the peak setting, which the display shows apart only while the setting is below what it can show.
// A line under the rows tells why HDR does not show (path tracing off, the game in full screen, Windows' HDR off for the
// display). A dropdown opens its list over the page with the page's catch-all behind it, and the catch-all closes it;
// the calibration box is not drawn while a list is open.

namespace
{
    constexpr size_t Slot_OnEvent  = 3;
    constexpr size_t Slot_Bind     = 17;
    constexpr size_t Slot_Localize = 18;
    constexpr size_t Slot_Apply    = 20;
    constexpr size_t Slot_Refresh  = 21;
    constexpr size_t Slot_Defaults = 22;

    constexpr ptrdiff_t Handler_Menus    = 0x14;
    constexpr ptrdiff_t Handler_Package  = 0x34;
    constexpr ptrdiff_t Handler_Page     = 0x38;
    constexpr ptrdiff_t Handler_Modified = 0x40;   // bool
    constexpr ptrdiff_t Menus_Handled    = 0x14;   // bool
    constexpr ptrdiff_t Event_Id         = 0x04;
    constexpr ptrdiff_t Child_Element    = 0x08;
    constexpr ptrdiff_t Child_Visible    = 0x18;   // bit 0
    constexpr ptrdiff_t Check_Checked    = 0x50;   // byte, a checkbox child's state after the click
    constexpr size_t    Check_SetChecked = 0x1C / sizeof(void*);
    constexpr ptrdiff_t Button_Label     = 0x28;   // wstring
    constexpr ptrdiff_t List_ItemsBegin  = 0x6C;
    constexpr ptrdiff_t List_ItemsEnd    = 0x70;
    constexpr size_t    List_ItemSize    = 0x3C;
    constexpr ptrdiff_t List_Rows        = 0xA6;   // byte, rows shown
    constexpr ptrdiff_t List_Selected    = 0xA8;   // short
    constexpr ptrdiff_t List_B6          = 0xB6;   // Bind sets it on the stock pages' lists; set alike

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

    constexpr uint32_t P_EnhancedHdr      = Crc32("P_EnhancedHdr");
    constexpr uint32_t B_EnhancedGeneral  = Crc32("B_EnhancedGeneral");
    constexpr uint32_t B_EnhancedGraphics = Crc32("B_EnhancedGraphics");
    constexpr uint32_t B_CatchAll         = Crc32("B_PTCatchAll");
    constexpr uint32_t L_Status           = Crc32("L_HdrStatus");
    constexpr uint32_t L_Calibration      = Crc32("L_HdrCalibration");

    constexpr const wchar_t* Package     = L"Localization\\Enhanced";
    constexpr const wchar_t* GamePackage = L"Localization\\PreGame_PC";
    constexpr const wchar_t* GameSection = L"MenuSettings";
    constexpr const wchar_t* Section     = L"Hdr";

    // The lists' values; 0 is automatic (peak, paper) or the scene's (HUD)
    constexpr float PeakValues[]      = { 0, 400, 500, 600, 700, 800, 1000, 1200, 1500, 2000 };
    constexpr float PaperValues[]     = { 0, 80, 100, 120, 160, 200, 240, 280, 320, 400 };
    constexpr float HighlightValues[] = { 0.0f, 0.25f, 0.5f, 0.75f, 1.0f, 1.5f, 2.0f };

    // The calibration box in the page's 640 x 480 units, under the text that explains it
    constexpr float CalibrationBox[4] = { 262.0f, 284.0f, 378.0f, 394.0f };

    struct Row
    {
        uint32_t label, button, other;   // a checkbox's value text, a dropdown's list
        const wchar_t* key;
    };
    constexpr Row OutputRow     = { Crc32("L_HdrOutput"), Crc32("B_HdrOutput"), Crc32("L_HdrOutputValue"), L"Label" };
    constexpr Row PeakRow       = { Crc32("L_HdrPeak"), Crc32("B_HdrPeak"), Crc32("Lst_HdrPeak"), L"Peak" };
    constexpr Row PaperRow      = { Crc32("L_HdrPaper"), Crc32("B_HdrPaper"), Crc32("Lst_HdrPaper"), L"Paper" };
    constexpr Row UiRow         = { Crc32("L_HdrUi"), Crc32("B_HdrUi"), Crc32("Lst_HdrUi"), L"Ui" };
    constexpr Row HighlightsRow = { Crc32("L_HdrHighlights"), Crc32("B_HdrHighlights"), Crc32("Lst_HdrHighlights"), L"Highlights" };

    constexpr const Row* Rows[]      = { &OutputRow, &PeakRow, &PaperRow, &UiRow, &HighlightsRow };
    constexpr const Row* Dropdowns[] = { &PeakRow, &PaperRow, &UiRow, &HighlightsRow };

    using OnEvent_t      = bool(__thiscall*)(void* self, void* event);
    using Action_t       = void(__thiscall*)(void* self);
    using FindArea_t     = void*(__thiscall*)(void* package, uint32_t id);
    using FindChild_t    = uint8_t*(__thiscall*)(void* page, uint32_t id);
    using SetChecked_t   = void(__thiscall*)(void* child, bool checked);
    using SetText_t      = void(__thiscall*)(void* element, const wchar_t* text);
    using SetFocus_t     = void(__thiscall*)(void* page, void* child);
    using ListSelect_t   = bool(__thiscall*)(void* list, int index, int unknown1, int unknown2);
    using ListAddItem_t  = void(__thiscall*)(void* list, const wchar_t* text, int unknown);
    using Assign_t       = void*(__thiscall*)(void* string, const wchar_t* text, size_t length);
    using SetLocalized_t = bool(__cdecl*)(void* page, uint32_t id, const wchar_t* section, const wchar_t* key,
                                          const wchar_t* package, bool caps);
    using Localize_t     = const wchar_t*(__cdecl*)(const wchar_t* section, const wchar_t* key, const wchar_t* package,
                                                    const wchar_t* language, int unknown, int optional);

    uintptr_t g_baseOnEvent = 0;
    uintptr_t g_baseLocalize = 0;

    FindArea_t     g_findArea = nullptr;
    FindChild_t    g_findChild = nullptr;
    SetText_t      g_setText = nullptr;
    SetLocalized_t g_setLocalized = nullptr;
    Localize_t     g_localize = nullptr;
    SetFocus_t     g_setFocus = nullptr;
    ListSelect_t   g_listSelect = nullptr;
    ListAddItem_t  g_listAddItem = nullptr;
    Action_t       g_listLayout = nullptr;
    Action_t       g_listClear = nullptr;
    Assign_t       g_assign = nullptr;

    uint8_t* g_handler = nullptr;   // the page's handler, as of its last Bind

    // What the page shows; saved on SAVE
    struct Values
    {
        bool on = false;
        int  peak = 0;         // indices into the value lists
        int  paper = 0;
        int  ui = 0;
        int  highlights = 4;   // 100%

        bool operator==(const Values&) const = default;
    };
    constexpr Values Defaults_{};   // the defaults in EnhancedSCCT.ini
    Values   g_shown;
    uint32_t g_openButton = 0;
    float    g_peakShown = -1.0f;   // the display's peak in the AUTO item, as last filled
    std::wstring g_statusShown, g_calibrationShown;

    template <typename T>
    T& Field(uint8_t* object, ptrdiff_t offset)
    {
        return *reinterpret_cast<T*>(object + offset);
    }

    template <size_t N>
    int Nearest(const float (&values)[N], float value)
    {
        int best = 0;
        for (int i = 1; i < static_cast<int>(N); ++i)
            if (std::abs(values[i] - value) < std::abs(values[best] - value))
                best = i;
        return best;
    }

    Values FromLook(const PathTracingHdrLook& look)
    {
        Values v;
        v.on = look.on;
        v.peak = Nearest(PeakValues, look.peak);
        v.paper = Nearest(PaperValues, look.paper);
        v.ui = Nearest(PaperValues, look.ui);
        v.highlights = Nearest(HighlightValues, look.highlights);
        return v;
    }

    PathTracingHdrLook ToLook(const Values& v)
    {
        PathTracingHdrLook look;
        look.on = v.on;
        look.peak = PeakValues[v.peak];
        look.paper = PaperValues[v.paper];
        look.ui = PaperValues[v.ui];
        look.highlights = HighlightValues[v.highlights];
        return look;
    }

    Values Saved()
    {
        return FromLook(PathTracing_HdrSaved());
    }

    uint8_t* FindChild(uint8_t* handler, uint32_t id)
    {
        auto page = Field<void*>(handler, Handler_Page);
        return page ? g_findChild(page, id) : nullptr;
    }

    uint8_t* Element(uint8_t* child)
    {
        return child ? Field<uint8_t*>(child, Child_Element) : nullptr;
    }

    bool Shown(uint8_t* child)
    {
        return child && (Field<uint8_t>(child, Child_Visible) & 1);
    }

    void Show(uint8_t* child, bool visible)
    {
        if (child)
            Field<uint8_t>(child, Child_Visible) = static_cast<uint8_t>((Field<uint8_t>(child, Child_Visible) & ~1) | (visible ? 1 : 0));
    }

    void Focus(uint8_t* handler, uint8_t* child)
    {
        if (child)
            g_setFocus(Field<void*>(handler, Handler_Page), child);
    }

    void Handled(uint8_t* handler, bool handled)
    {
        Field<bool>(Field<uint8_t*>(handler, Handler_Menus), Menus_Handled) = handled;
    }

    std::wstring Text(const wchar_t* key)
    {
        auto s = g_localize(Section, key, Package, nullptr, 0, 1);
        return std::wstring(s ? s : L"");
    }

    std::wstring NitsText(float nits)
    {
        return std::format(L"{} {}", static_cast<int>(nits), Text(L"Nits"));
    }

    // The texts of a dropdown's items
    std::vector<std::wstring> Items(const Row* row)
    {
        std::vector<std::wstring> items;
        if (row == &HighlightsRow)
        {
            for (float h : HighlightValues)
                items.push_back(h == 0.0f ? Text(L"Off") : std::format(L"{}%", static_cast<int>(std::lround(h * 100.0f))));
            return items;
        }
        const auto& values = row == &PeakRow ? PeakValues : PaperValues;
        for (float nits : values)
        {
            if (nits > 0.0f)
                items.push_back(NitsText(nits));
            else if (row == &UiRow)
                items.push_back(Text(L"Same"));
            else
            {
                const float display = row == &PeakRow ? PathTracing_HdrDisplayPeak() : PathTracing_HdrDisplayWhite();
                items.push_back(display > 0.0f ? std::format(L"{} ({})", Text(L"Auto"), static_cast<int>(std::lround(display)))
                                               : Text(L"Auto"));
            }
        }
        return items;
    }

    int& Picked(const Row* row, Values& v)
    {
        if (row == &PeakRow)
            return v.peak;
        if (row == &PaperRow)
            return v.paper;
        if (row == &UiRow)
            return v.ui;
        return v.highlights;
    }

    void FillLists(uint8_t* handler)
    {
        g_peakShown = PathTracing_HdrDisplayPeak();
        for (auto row : Dropdowns)
        {
            auto list = Element(FindChild(handler, row->other));
            if (!list)
                continue;
            if (g_listClear)
                g_listClear(list);
            else if (Field<uint8_t*>(list, List_ItemsEnd) != Field<uint8_t*>(list, List_ItemsBegin))
                continue;
            for (const auto& text : Items(row))
                g_listAddItem(list, text.c_str(), 0);
            Field<uint8_t>(list, List_B6) = 1;
            Field<uint8_t>(list, List_Rows) = static_cast<uint8_t>(
                (Field<uint8_t*>(list, List_ItemsEnd) - Field<uint8_t*>(list, List_ItemsBegin)) / List_ItemSize);
            g_listLayout(list);
        }
    }

    void CloseLists(uint8_t* handler)
    {
        Show(FindChild(handler, B_CatchAll), false);
        for (auto row : Dropdowns)
            Show(FindChild(handler, row->other), false);
        g_openButton = 0;
    }

    void ShowAll(uint8_t* handler)
    {
        if (auto check = FindChild(handler, OutputRow.button))
        {
            if ((Field<uint8_t>(check, Check_Checked) != 0) != g_shown.on)
                reinterpret_cast<SetChecked_t>((*reinterpret_cast<uintptr_t**>(check))[Check_SetChecked])(check, g_shown.on);
            if (auto value = Element(FindChild(handler, OutputRow.other)))
                g_setText(value, g_localize(GameSection, g_shown.on ? L"ON" : L"OFF", GamePackage, nullptr, 0, 1));
        }
        for (auto row : Dropdowns)
        {
            const int picked = Picked(row, g_shown);
            const auto items = Items(row);
            if (picked < 0 || picked >= static_cast<int>(items.size()))
                continue;
            if (auto button = Element(FindChild(handler, row->button)))
                g_assign(button + Button_Label, items[picked].c_str(), items[picked].size());
            if (auto list = Element(FindChild(handler, row->other)))
                g_listSelect(list, picked, 0, 0);
        }
    }

    void Changed(uint8_t* handler)
    {
        ShowAll(handler);
        Field<bool>(handler, Handler_Modified) = !(g_shown == Saved());
    }

    void SetLine(uint8_t* handler, uint32_t id, const std::wstring& text, std::wstring& shown)
    {
        if (text == shown)
            return;
        if (auto element = Element(FindChild(handler, id)))
        {
            g_setText(element, text.empty() ? L" " : text.c_str());
            shown = text;
        }
    }

    bool __fastcall Bind(uint8_t* self, void*)
    {
        g_handler = self;
        auto package = Field<void*>(self, Handler_Package);
        Field<void*>(self, Handler_Page) = package ? g_findArea(package, P_EnhancedHdr) : nullptr;
        return Field<void*>(self, Handler_Page) != nullptr;
    }

    void __fastcall Localize(uint8_t* self, void*)
    {
        reinterpret_cast<Action_t>(g_baseLocalize)(self);

        auto page = Field<void*>(self, Handler_Page);
        if (!page)
            return;
        for (auto row : Rows)
            g_setLocalized(page, row->label, Section, row->key, Package, true);
        g_setLocalized(page, B_EnhancedGeneral, L"EnhancedPages", L"General", Package, true);
        g_setLocalized(page, B_EnhancedGraphics, L"EnhancedPages", L"Graphics", Package, true);
        g_statusShown.clear();
        g_calibrationShown.clear();
    }

    void __fastcall Refresh(uint8_t* self, void*)
    {
        CloseLists(self);
        FillLists(self);
        g_shown = Saved();
        ShowAll(self);
        Field<bool>(self, Handler_Modified) = false;
    }

    void __fastcall Apply(uint8_t* self, void*)
    {
        const Values saved = Saved();
        const Values& v = g_shown;
        if (!(v == saved))
        {
            // Only what the page changed: a value set in the ini between the list's steps stays as it is
            PathTracingHdrLook look = PathTracing_HdrSaved();
            look.on = v.on;
            if (v.peak != saved.peak)
                look.peak = PeakValues[v.peak];
            if (v.paper != saved.paper)
                look.paper = PaperValues[v.paper];
            if (v.ui != saved.ui)
                look.ui = PaperValues[v.ui];
            if (v.highlights != saved.highlights)
                look.highlights = HighlightValues[v.highlights];
            PathTracing_SetHdrLook(look);
        }
        // A setting that was not written stays as it is in effect
        g_shown = Saved();
        ShowAll(self);
        Field<bool>(self, Handler_Modified) = false;
    }

    void __fastcall Defaults(uint8_t* self, void*)
    {
        CloseLists(self);
        g_shown = Defaults_;
        Changed(self);
    }

    bool __fastcall OnEvent(uint8_t* self, void*, uint8_t* event)
    {
        const uint32_t id = Field<uint32_t>(event, Event_Id);

        for (auto row : Dropdowns)
        {
            if (id == row->button)
            {
                auto list = FindChild(self, row->other);
                const bool open = list && !Shown(list);
                CloseLists(self);
                if (open)
                {
                    Show(FindChild(self, B_CatchAll), true);
                    Show(list, true);
                    g_openButton = row->button;
                    Focus(self, list);
                }
                else
                {
                    Focus(self, FindChild(self, row->button));
                }
                Handled(self, true);
                return true;
            }

            if (id == row->other)
            {
                auto list = FindChild(self, row->other);
                const short index = list ? Field<short>(Element(list), List_Selected) : -1;
                CloseLists(self);
                Focus(self, FindChild(self, row->button));
                if (index >= 0 && index < static_cast<short>(Items(row).size()))
                {
                    Picked(row, g_shown) = index;
                    Changed(self);
                }
                Handled(self, true);
                return true;
            }
        }

        if (id == B_CatchAll)
        {
            auto refocus = FindChild(self, g_openButton ? g_openButton : OutputRow.button);
            CloseLists(self);
            Focus(self, refocus);
            Handled(self, true);
            return true;
        }

        if (id == OutputRow.button)
        {
            if (auto check = FindChild(self, id))
            {
                g_shown.on = Field<uint8_t>(check, Check_Checked) != 0;
                Changed(self);
            }
            Handled(self, true);
            return true;
        }

        return reinterpret_cast<OnEvent_t>(g_baseOnEvent)(self, event);
    }

    bool Resolve()
    {
        auto findArea     = hook::pattern("8B 41 08 8B 49 0C 3B C1 56 74 13 8B 54 24 08 90 8B 30 39 56 14");
        auto findChild    = hook::pattern("8B 41 08 8B 49 0C 3B C1 56 74 13 8B 54 24 08 90 8B 30 39 56 04");
        auto setText      = hook::pattern("56 57 8B 7C 24 0C 57 8B F1 E8 ? ? ? ? 83 C4 04 50 57 8D 4E 38");
        auto setLocalized = hook::pattern("8B 4C 24 04 83 EC 48 85 C9 0F 84 ? ? ? ? 8B 44 24 50 50 E8 ? ? ? ? 85 C0 0F 84 ? ? ? ? 56 8B 70 08 85 F6 0F 84 ? ? ? ? 8B 4C 24 60 8B 54 24 5C");
        auto localize     = hook::pattern("81 EC 04 02 00 00 A1 ? ? ? ? 89 84 24 00 02 00 00 A1 ? ? ? ? 56 8B F0 81 E6 FF 00 00 00");
        auto setFocus     = hook::pattern("56 57 8B F9 8B 4F 24 85 C9 74 05 8B 01");
        auto listSelect   = hook::pattern("51 53 55 56 8B F1 8B 46 6C 57 66 8B BE A8 00 00 00");
        auto listAddItem  = hook::pattern("8B 44 24 08 83 EC 3C 55 8B 6C 24 44");
        auto listLayout   = hook::pattern("83 EC 0C 55 56 57 8B F1 8B 4E 04 33 FF");
        auto listClear    = hook::pattern("51 53 56 8B F1 8B 46 6C 57 8D 7E 68");
        auto assignCall   = hook::pattern("56 57 8B 7C 24 0C 57 8B F1 E8 ? ? ? ? 83 C4 04 50 57 8D 4E 28 E8 ? ? ? ? 5F 5E C2 04 00");
        if (findArea.size() != 1 || findChild.size() != 1 || setText.size() != 1 || setLocalized.size() != 1 || localize.size() != 1 ||
            setFocus.size() != 1 || listSelect.size() != 1 || listAddItem.size() != 1 || listLayout.size() != 1 || assignCall.size() != 1)
            return false;

        g_findArea     = reinterpret_cast<FindArea_t>(findArea.get_first(0));
        g_findChild    = reinterpret_cast<FindChild_t>(findChild.get_first(0));
        g_setText      = reinterpret_cast<SetText_t>(setText.get_first(0));
        g_setLocalized = reinterpret_cast<SetLocalized_t>(setLocalized.get_first(0));
        g_localize     = reinterpret_cast<Localize_t>(localize.get_first(0));
        g_setFocus     = reinterpret_cast<SetFocus_t>(setFocus.get_first(0));
        g_listSelect   = reinterpret_cast<ListSelect_t>(listSelect.get_first(0));
        g_listAddItem  = reinterpret_cast<ListAddItem_t>(listAddItem.get_first(0));
        g_listLayout   = reinterpret_cast<Action_t>(listLayout.get_first(0));
        g_assign       = reinterpret_cast<Assign_t>(injector::GetBranchDestination(assignCall.get_first(0x16)).as_int());
        if (listClear.size() == 1)
            g_listClear = reinterpret_cast<Action_t>(listClear.get_first(0));
        return true;
    }
}

uint32_t EnhancedHdr_PageId()
{
    return P_EnhancedHdr;
}

bool EnhancedHdr_FillVTable(uintptr_t* vtable)
{
    if (!Resolve())
    {
        spdlog::error("EnhancedHdr: pattern not found, the HDR page gets no handler");
        return false;
    }

    g_baseOnEvent  = vtable[Slot_OnEvent];
    g_baseLocalize = vtable[Slot_Localize];
    vtable[Slot_OnEvent]  = reinterpret_cast<uintptr_t>(&OnEvent);
    vtable[Slot_Bind]     = reinterpret_cast<uintptr_t>(&Bind);
    vtable[Slot_Localize] = reinterpret_cast<uintptr_t>(&Localize);
    vtable[Slot_Apply]    = reinterpret_cast<uintptr_t>(&Apply);
    vtable[Slot_Refresh]  = reinterpret_cast<uintptr_t>(&Refresh);
    vtable[Slot_Defaults] = reinterpret_cast<uintptr_t>(&Defaults);
    return true;
}

void EnhancedHdr_Shown(uint8_t* page)
{
    auto self = g_handler;
    if (!self || Field<uint8_t*>(self, Handler_Page) != page)
        return;

    // The display's peak became known (it is read while HDR runs or this page is on top): the AUTO item shows it
    if (PathTracing_HdrDisplayPeak() != g_peakShown && !g_openButton)
    {
        FillLists(self);
        ShowAll(self);
    }

    const auto state = PathTracing_HdrState();
    PathTracingHdrLook look = ToLook(g_shown);
    look.calibrate = g_shown.on && state == PathTracingHdrState::Ready && !g_openButton;
    std::copy_n(CalibrationBox, 4, look.calRect);
    PathTracing_HdrPreview(look);

    const wchar_t* statusKey = state == PathTracingHdrState::NoPathTracing ? L"StatusNoPathTracing"
                             : state == PathTracingHdrState::FullScreen    ? L"StatusFullScreen"
                             : state == PathTracingHdrState::DisplayNotHdr ? L"StatusDisplay"
                             : state == PathTracingHdrState::Failed        ? L"StatusFailed" : nullptr;
    SetLine(self, L_Status, statusKey ? Text(statusKey) : std::wstring(), g_statusShown);
    SetLine(self, L_Calibration, look.calibrate ? Text(L"Calibration") : std::wstring(), g_calibrationShown);
}
