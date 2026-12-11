#include "stdafx.h"
#include "enhanced_graphics.hpp"
#include "config.hpp"
#include "pathtracing/pathtracing.hpp"
#include "pathtracing/pt_device.hpp"
#include "pathtracing/pt_runtime_files.hpp"
#include "smaa.hpp"
#include "turn_off_distance.hpp"

// The Enhanced tab's Graphics page: PATH TRACING and its options (TRACED LIGHT LEVEL among them), SMAA and SHADOW
// DISTANCE, and the HDR button to the HDR page (enhanced_hdr.cpp). Its rows take effect on SAVE, as the rest of the settings do. PATH TRACING, RELIEF and turning TRACED
// LIGHT LEVEL on are read when the game starts: their value shows RESTART until then. With PATH TRACING checked, SMAA and SHADOW DISTANCE are greyed (the traced image has neither);
// with it unchecked, the path tracing rows are. A dropdown opens its list over the page with the page's catch-all
// behind it, and the catch-all closes it.
// The first time PATH TRACING is checked, a YES / NO box says it is still a work in progress; NO unchecks it, YES
// keeps it checked and the box is not shown again (Graphics.PathTracingWarned).
// Path tracing's upscaler files may not ship with the mod: with PATH TRACING checked and them missing, a box offers to
// download them from AMD's or NVIDIA's own release (pt_runtime_files.cpp); the label shows the progress, and once they
// are in place a box offers to restart the game. Boxes open from the page's tick, never from inside another box.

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

    constexpr uint32_t P_EnhancedGraphics = Crc32("P_EnhancedGraphics");
    constexpr uint32_t B_EnhancedGeneral  = Crc32("B_EnhancedGeneral");
    constexpr uint32_t B_EnhancedHdr      = Crc32("B_EnhancedHdr");
    constexpr uint32_t B_CatchAll         = Crc32("B_PTCatchAll");

    constexpr const wchar_t* Package     = L"Localization\\Enhanced";
    constexpr const wchar_t* GamePackage = L"Localization\\PreGame_PC";
    constexpr const wchar_t* GameSection = L"MenuSettings";
    constexpr const wchar_t* PtSection   = L"PathTracing";

    constexpr const wchar_t* UpscalerKeys[]    = { L"UpscalerAuto", L"UpscalerFSR", L"UpscalerDLSS" };
    constexpr const wchar_t* QualityKeys[]     = { L"QualityNative", L"QualityQuality", L"QualityBalanced",
                                                   L"QualityPerformance", L"QualityUltra" };
    constexpr uint32_t       BounceValues[]    = { 1, 2, 3, 4 };
    constexpr float          SharpnessValues[] = { 0.0f, 0.25f, 0.50f, 0.75f, 1.0f };
    constexpr float          Distances[]       = { 1.0f, 2.0f, 4.0f, 8.0f };   // TurnOffDistanceScale

    // A row's label, its button (checkbox or dropdown) and, for a checkbox its value text, for a dropdown its list
    struct Row
    {
        uint32_t label, button, other;
        const wchar_t* section;
        const wchar_t* key;
    };
    constexpr Row PathTracingRow = { Crc32("L_PathTracing"), Crc32("B_PathTracing"), Crc32("L_PathTracingValue"), PtSection, L"Label" };
    constexpr Row UpscalerRow    = { Crc32("L_PTUpscaler"), Crc32("B_PTUpscaler"), Crc32("Lst_PTUpscaler"), PtSection, L"Upscaler" };
    constexpr Row QualityRow     = { Crc32("L_PTQuality"), Crc32("B_PTQuality"), Crc32("Lst_PTQuality"), PtSection, L"Quality" };
    constexpr Row BouncesRow     = { Crc32("L_PTBounces"), Crc32("B_PTBounces"), Crc32("Lst_PTBounces"), PtSection, L"Bounces" };
    constexpr Row DenoiserRow    = { Crc32("L_PTDenoiser"), Crc32("B_PTDenoiser"), Crc32("L_PTDenoiserValue"), PtSection, L"Denoiser" };
    constexpr Row SharpnessRow   = { Crc32("L_PTSharpness"), Crc32("B_PTSharpness"), Crc32("Lst_PTSharpness"), PtSection, L"Sharpness" };
    constexpr Row ReliefRow      = { Crc32("L_PTRelief"), Crc32("B_PTRelief"), Crc32("L_PTReliefValue"), PtSection, L"Relief" };
    constexpr Row FogRow         = { Crc32("L_PTFog"), Crc32("B_PTFog"), Crc32("L_PTFogValue"), PtSection, L"Fog" };
    constexpr Row LightLevelRow  = { Crc32("L_PTLightLevel"), Crc32("B_PTLightLevel"), Crc32("L_PTLightLevelValue"), PtSection, L"LightLevel" };
    constexpr Row SmaaRow        = { Crc32("L_SMAA"), Crc32("B_SMAA"), Crc32("L_SMAAValue"), L"SMAA", L"Label" };
    constexpr Row DistanceRow    = { Crc32("L_ShadowDistance"), Crc32("B_ShadowDistance"), Crc32("Lst_ShadowDistance"), L"ShadowDistance", L"Label" };

    constexpr const Row* Rows[]       = { &PathTracingRow, &UpscalerRow, &QualityRow, &BouncesRow, &DenoiserRow, &SharpnessRow,
                                          &ReliefRow, &FogRow, &LightLevelRow, &SmaaRow, &DistanceRow };
    constexpr const Row* Dropdowns[]  = { &UpscalerRow, &QualityRow, &BouncesRow, &SharpnessRow, &DistanceRow };
    constexpr const Row* TracerRows[] = { &UpscalerRow, &QualityRow, &BouncesRow, &DenoiserRow, &SharpnessRow, &ReliefRow, &FogRow,
                                          &LightLevelRow };
    constexpr const Row* RasterRows[] = { &SmaaRow, &DistanceRow };

    using OnEvent_t      = bool(__thiscall*)(void* self, void* event);
    using Action_t       = void(__thiscall*)(void* self);
    using FindArea_t     = void*(__thiscall*)(void* package, uint32_t id);
    using FindChild_t    = uint8_t*(__thiscall*)(void* page, uint32_t id);
    using SetChecked_t   = void(__thiscall*)(void* child, bool checked);
    using SetEnabled_t   = void(__thiscall*)(void* child, bool enabled);
    using SetText_t      = void(__thiscall*)(void* element, const wchar_t* text);
    using SetFocus_t     = void(__thiscall*)(void* page, void* child);
    using ListSelect_t   = bool(__thiscall*)(void* list, int index, int unknown1, int unknown2);
    using ListAddItem_t  = void(__thiscall*)(void* list, const wchar_t* text, int unknown);
    using Assign_t       = void*(__thiscall*)(void* string, const wchar_t* text, size_t length);
    using SetLocalized_t = bool(__cdecl*)(void* page, uint32_t id, const wchar_t* section, const wchar_t* key,
                                          const wchar_t* package, bool caps);
    using Localize_t     = const wchar_t*(__cdecl*)(const wchar_t* section, const wchar_t* key, const wchar_t* package,
                                                    const wchar_t* language, int unknown, int optional);

    // The settings handler's message box listener, thiscall(box id), RET 4: slot 0 for YES, slot 1 for NO
    constexpr ptrdiff_t Handler_BoxListener = 0x10;
    constexpr size_t    ListenerSlots = 3;
    constexpr int       Box_Warning = 0x7E01;   // ours; the stock pages' boxes are 0x12D and the like
    constexpr int       Box_Download = 0x7E02;
    constexpr int       Box_Restart = 0x7E03;
    constexpr int       Box_YesNo   = 8;

    struct BoxText
    {
        const wchar_t* data;
        int            count;   // with the terminator
        int            capacity;
    };
    using MsgBox_t = char(__thiscall*)(void* menus, int id, const BoxText* title, const BoxText* message, int flags, int unknown,
                                       void* listener, const BoxText* accept, const BoxText* cancel, int, int, int);

    Config::Value bPtWarned("Graphics", "PathTracingWarned", 0);

    int          g_pendingBox = 0;          // opened at the page's next tick
    bool         g_restartOffered = false;
    uint8_t*     g_handler = nullptr;       // the page's handler, as of its last Bind
    std::wstring g_labelShown;              // the PATH TRACING label as last set

    uintptr_t g_listenerVTable[ListenerSlots]{};
    uintptr_t g_baseListener[ListenerSlots]{};
    uintptr_t g_baseOnEvent = 0;
    uintptr_t g_baseLocalize = 0;

    FindArea_t     g_findArea = nullptr;
    FindChild_t    g_findChild = nullptr;
    SetText_t      g_setText = nullptr;
    SetEnabled_t   g_setEnabled = nullptr;
    SetLocalized_t g_setLocalized = nullptr;
    Localize_t     g_localize = nullptr;
    SetFocus_t     g_setFocus = nullptr;
    ListSelect_t   g_listSelect = nullptr;
    ListAddItem_t  g_listAddItem = nullptr;
    Action_t       g_listLayout = nullptr;
    Action_t       g_listClear = nullptr;
    Assign_t       g_assign = nullptr;
    MsgBox_t       g_msgBox = nullptr;

    // What the page shows; saved on SAVE
    struct Values
    {
        bool     pathTracing = false;
        uint32_t upscaler = 0;
        uint32_t quality = 1;
        uint32_t bounces = 2;
        bool     denoiser = true;
        int      sharpness = 1;   // index into SharpnessValues
        bool     relief = false;
        bool     fog = true;
        bool     lightLevel = false;
        bool     smaa = false;
        int      distance = 0;    // index into Distances

        bool operator==(const Values&) const = default;
    };
    constexpr Values Defaults_{};   // the defaults in EnhancedSCCT.ini
    Values g_shown;
    uint32_t g_openButton = 0;

    template <typename T>
    T& Field(uint8_t* object, ptrdiff_t offset)
    {
        return *reinterpret_cast<T*>(object + offset);
    }

    template <typename T, size_t N>
    int Nearest(const T (&values)[N], T value)
    {
        int best = 0;
        for (int i = 1; i < static_cast<int>(N); ++i)
            if (std::abs(static_cast<float>(values[i]) - static_cast<float>(value)) <
                std::abs(static_cast<float>(values[best]) - static_cast<float>(value)))
                best = i;
        return best;
    }

    Values Saved()
    {
        Values v;
        v.pathTracing = PathTracing_Setting();
        v.upscaler    = std::min<uint32_t>(PathTracing_Upscaler(), static_cast<uint32_t>(std::size(UpscalerKeys) - 1));
        v.quality     = std::min<uint32_t>(PathTracing_UpscaleQuality(), static_cast<uint32_t>(std::size(QualityKeys) - 1));
        v.bounces     = std::clamp(PathTracing_Bounces(), 1u, 4u);
        v.denoiser    = PathTracing_Denoiser();
        v.sharpness   = Nearest(SharpnessValues, PathTracing_Sharpness());
        v.relief      = PathTracing_Relief();
        v.fog         = PathTracing_Fog();
        v.lightLevel  = PathTracing_LightLevel();
        v.smaa        = Smaa_Enabled();
        v.distance    = Nearest(Distances, TurnOffDistance_Scale());
        if (!pt::Device::Supported())
            v.pathTracing = false;
        return v;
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

    const wchar_t* Text(const wchar_t* key)
    {
        return g_localize(PtSection, key, Package, nullptr, 0, 1);
    }

    std::wstring SharpnessText(int index)
    {
        return std::format(L"{}%", static_cast<int>(std::lround(SharpnessValues[index] * 100.0f)));
    }

    std::wstring DistanceText(int index)
    {
        return std::format(L"{}X", Distances[index]);
    }

    // The texts of a dropdown's items, and the one picked
    std::vector<std::wstring> Items(const Row* row)
    {
        std::vector<std::wstring> items;
        if (row == &UpscalerRow)
            for (auto key : UpscalerKeys)
                items.emplace_back(Text(key));
        else if (row == &QualityRow)
            for (auto key : QualityKeys)
                items.emplace_back(Text(key));
        else if (row == &BouncesRow)
            for (uint32_t bounces : BounceValues)
                items.push_back(std::format(L"{}", bounces));
        else if (row == &SharpnessRow)
            for (int i = 0; i < static_cast<int>(std::size(SharpnessValues)); ++i)
                items.push_back(SharpnessText(i));
        else
            for (int i = 0; i < static_cast<int>(std::size(Distances)); ++i)
                items.push_back(DistanceText(i));
        return items;
    }

    int& Picked(const Row* row, Values& v)
    {
        static int bounces;
        if (row == &UpscalerRow)
            return reinterpret_cast<int&>(v.upscaler);
        if (row == &QualityRow)
            return reinterpret_cast<int&>(v.quality);
        if (row == &SharpnessRow)
            return v.sharpness;
        if (row == &DistanceRow)
            return v.distance;
        bounces = static_cast<int>(v.bounces) - 1;
        return bounces;
    }

    void FillLists(uint8_t* handler)
    {
        for (auto row : Dropdowns)
        {
            auto list = Element(FindChild(handler, row->other));
            if (!list)
                continue;
            if (g_listClear)
                g_listClear(list);
            else if (List_ItemSize && Field<uint8_t*>(list, List_ItemsEnd) != Field<uint8_t*>(list, List_ItemsBegin))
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

    void ShowCheck(uint8_t* handler, const Row& row, bool checked, bool restart = false)
    {
        auto check = FindChild(handler, row.button);
        if (!check)
            return;
        if ((Field<uint8_t>(check, Check_Checked) != 0) != checked)
            reinterpret_cast<SetChecked_t>((*reinterpret_cast<uintptr_t**>(check))[Check_SetChecked])(check, checked);
        if (auto value = Element(FindChild(handler, row.other)))
            g_setText(value, restart ? Text(L"Restart") : g_localize(GameSection, checked ? L"ON" : L"OFF", GamePackage, nullptr, 0, 1));
    }

    void ShowDropdown(uint8_t* handler, const Row* row)
    {
        const int picked = Picked(row, g_shown);
        const auto items = Items(row);
        if (picked < 0 || picked >= static_cast<int>(items.size()))
            return;
        if (auto button = Element(FindChild(handler, row->button)))
            g_assign(button + Button_Label, items[picked].c_str(), items[picked].size());
        if (auto list = Element(FindChild(handler, row->other)))
            g_listSelect(list, picked, 0, 0);
    }

    void ShowAll(uint8_t* handler)
    {
        const bool supported = pt::Device::Supported();
        if (!supported)
            g_shown.pathTracing = false;

        const bool filesNew = PtFiles_Status().state == PtFilesState::Done;
        ShowCheck(handler, PathTracingRow, g_shown.pathTracing,
            g_shown.pathTracing != pt::Device::Active() || (g_shown.pathTracing && filesNew));
        ShowCheck(handler, DenoiserRow, g_shown.denoiser);
        ShowCheck(handler, ReliefRow, g_shown.relief, pt::Device::Active() && g_shown.relief != PathTracing_ReliefRunning());
        ShowCheck(handler, FogRow, g_shown.fog);
        // Off takes effect at once, on at the next start of the game
        ShowCheck(handler, LightLevelRow, g_shown.lightLevel,
            pt::Device::Active() && g_shown.lightLevel && !PathTracing_LightLevelRunning());
        ShowCheck(handler, SmaaRow, g_shown.smaa);
        for (auto row : Dropdowns)
            ShowDropdown(handler, row);

        if (auto check = FindChild(handler, PathTracingRow.button))
            g_setEnabled(check, supported);
        for (auto row : TracerRows)
            if (auto button = FindChild(handler, row->button))
                g_setEnabled(button, g_shown.pathTracing);
        for (auto row : RasterRows)
            if (auto button = FindChild(handler, row->button))
                g_setEnabled(button, !g_shown.pathTracing);
    }

    void Changed(uint8_t* handler)
    {
        ShowAll(handler);
        Field<bool>(handler, Handler_Modified) = !(g_shown == Saved());
    }

    bool FilesMissing()
    {
        const auto state = PtFiles_Status().state;
        return state == PtFilesState::Missing || state == PtFilesState::Failed;
    }

    // What checking PATH TRACING asks next: the work-in-progress notice once, then the download if the files are missing
    void AskNext()
    {
        if (bPtWarned == 0)
            g_pendingBox = Box_Warning;
        else if (FilesMissing())
            g_pendingBox = Box_Download;
    }

    std::wstring Localized(const wchar_t* section, const wchar_t* key, const wchar_t* package)
    {
        auto s = g_localize(section, key, package, nullptr, 0, 1);
        return std::wstring(s ? s : L"");
    }

    void Replace(std::wstring& text, std::wstring_view token, std::wstring_view value)
    {
        for (size_t at = text.find(token); at != std::wstring::npos; at = text.find(token, at + value.size()))
            text.replace(at, token.size(), value);
    }

    bool OpenBox(uint8_t* self, int box)
    {
        if (!g_msgBox)
            return false;

        const wchar_t* titleKey = box == Box_Warning ? L"WarnTitle" : box == Box_Download ? L"DownloadTitle" : L"RestartTitle";
        const wchar_t* textKey  = box == Box_Warning ? L"WarnText" : box == Box_Download ? L"DownloadText" : L"RestartText";
        const std::wstring title = Localized(PtSection, titleKey, Package);
        std::wstring message     = Localized(PtSection, textKey, Package);
        const bool nvidia = std::wstring_view(PtFiles_Vendor()) == L"NVIDIA";
        Replace(message, L"%VENDOR%", PtFiles_Vendor());
        Replace(message, L"%MB%", std::to_wstring(PtFiles_DownloadMB()));
        Replace(message, L"%SOURCE%", nvidia ? L"github.com/NVIDIA-RTX/Streamline" : L"github.com/GPUOpen-LibrariesAndSDKs/FidelityFX-SDK");
        const std::wstring yes = Localized(L"MESSAGEBOX", L"Yes", L"Localization\\System");
        const std::wstring no  = Localized(L"MESSAGEBOX", L"No", L"Localization\\System");
        auto view = [](const std::wstring& s) { const int count = static_cast<int>(s.size()) + 1; return BoxText{ s.c_str(), count, count }; };
        const BoxText texts[] = { view(title), view(message), view(yes), view(no) };

        return g_msgBox(Field<void*>(self, Handler_Menus), box, &texts[0], &texts[1], Box_YesNo, 1,
            self + Handler_BoxListener, &texts[2], &texts[3], 0, 0, 0) != 0;
    }

    void __fastcall Apply(uint8_t* self, void*);

    // YES / NO on one of the page's boxes; the listener sits inside the handler
    void Answer(uint8_t* listener, int box, bool yes)
    {
        auto self = listener - Handler_BoxListener;
        if (box != Box_Warning && box != Box_Download && box != Box_Restart)
        {
            reinterpret_cast<void(__thiscall*)(void*, int)>(g_baseListener[yes ? 0 : 1])(listener, box);
            return;
        }

        if (box == Box_Restart)
        {
            if (yes)
            {
                Apply(self, nullptr);
                PtFiles_Restart();
            }
            return;
        }

        if (!yes)
            g_shown.pathTracing = false;
        else if (box == Box_Warning)
        {
            auto warned = bPtWarned;
            warned.value = 1.0f;
            if (Config::Write(warned))
                bPtWarned.value = 1.0f;
            AskNext();
        }
        else
        {
            PtFiles_StartDownload();
        }
        Changed(self);
        Focus(self, FindChild(self, PathTracingRow.button));
    }

    void __fastcall AnswerYes(uint8_t* listener, void*, int box) { Answer(listener, box, true); }
    void __fastcall AnswerNo(uint8_t* listener, void*, int box) { Answer(listener, box, false); }

    // The PATH TRACING label tells how its files stand
    void ShowFiles(uint8_t* handler)
    {
        const auto files = PtFiles_Status();
        std::wstring label = Localized(PtSection, L"Label", Package);
        if (files.state == PtFilesState::Downloading)
            label += std::format(L" ({} {}%)", Localized(PtSection, L"Downloading", Package), files.percent);
        else if (files.state == PtFilesState::Failed)
            label += L" (" + Localized(PtSection, L"DownloadFailed", Package) + L")";
        else if (files.state == PtFilesState::Missing && g_shown.pathTracing)
            label += L" (" + Localized(PtSection, L"FilesMissing", Package) + L")";
        if (label == g_labelShown)
            return;
        if (auto text = Element(FindChild(handler, PathTracingRow.label)))
        {
            g_setText(text, label.c_str());
            g_labelShown = label;
        }
    }

    bool __fastcall Bind(uint8_t* self, void*)
    {
        // The handler answers its own message box
        g_handler = self;
        auto& listener = Field<uintptr_t*>(self, Handler_BoxListener);
        if (listener && listener != g_listenerVTable)
        {
            std::copy_n(listener, ListenerSlots, g_baseListener);
            std::copy_n(listener, ListenerSlots, g_listenerVTable);
            g_listenerVTable[0] = reinterpret_cast<uintptr_t>(&AnswerYes);
            g_listenerVTable[1] = reinterpret_cast<uintptr_t>(&AnswerNo);
            listener = g_listenerVTable;
        }

        auto package = Field<void*>(self, Handler_Package);
        Field<void*>(self, Handler_Page) = package ? g_findArea(package, P_EnhancedGraphics) : nullptr;
        return Field<void*>(self, Handler_Page) != nullptr;
    }

    void __fastcall Localize(uint8_t* self, void*)
    {
        reinterpret_cast<Action_t>(g_baseLocalize)(self);

        auto page = Field<void*>(self, Handler_Page);
        if (!page)
            return;
        for (auto row : Rows)
            g_setLocalized(page, row->label, row->section, row->key, Package, true);
        g_setLocalized(page, B_EnhancedGeneral, L"EnhancedPages", L"General", Package, true);
        g_setLocalized(page, B_EnhancedHdr, L"EnhancedPages", L"Hdr", Package, true);
        g_labelShown.clear();
    }

    void __fastcall Refresh(uint8_t* self, void*)
    {
        CloseLists(self);
        FillLists(self);
        g_shown = Saved();
        ShowAll(self);
        Field<bool>(self, Handler_Modified) = false;

        // Path tracing on without its files: the download is offered when the page shows
        if (g_shown.pathTracing && FilesMissing())
            AskNext();
    }

    void __fastcall Apply(uint8_t* self, void*)
    {
        const Values saved = Saved();
        const Values& v = g_shown;
        if (v.pathTracing != saved.pathTracing)
            PathTracing_Set(v.pathTracing);
        if (v.upscaler != saved.upscaler)
            PathTracing_SetUpscaler(v.upscaler);
        if (v.quality != saved.quality)
            PathTracing_SetUpscaleQuality(v.quality);
        if (v.bounces != saved.bounces)
            PathTracing_SetBounces(v.bounces);
        if (v.denoiser != saved.denoiser)
            PathTracing_SetDenoiser(v.denoiser);
        if (v.sharpness != saved.sharpness)
            PathTracing_SetSharpness(SharpnessValues[v.sharpness]);
        if (v.relief != saved.relief)
            PathTracing_SetRelief(v.relief);
        if (v.fog != saved.fog)
            PathTracing_SetFog(v.fog);
        if (v.lightLevel != saved.lightLevel)
            PathTracing_SetLightLevel(v.lightLevel);
        if (v.smaa != saved.smaa)
            Smaa_Set(v.smaa);
        if (v.distance != saved.distance)
            TurnOffDistance_Set(Distances[v.distance]);

        // A setter that refused leaves its row as it is in effect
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
                    if (row == &BouncesRow)
                        g_shown.bounces = BounceValues[index];
                    else
                        Picked(row, g_shown) = index;
                    Changed(self);
                }
                Handled(self, true);
                return true;
            }
        }

        if (id == B_CatchAll)
        {
            auto refocus = FindChild(self, g_openButton ? g_openButton : PathTracingRow.button);
            CloseLists(self);
            Focus(self, refocus);
            Handled(self, true);
            return true;
        }

        for (auto [row, value] : { std::pair{ &PathTracingRow, &g_shown.pathTracing }, std::pair{ &DenoiserRow, &g_shown.denoiser },
                                   std::pair{ &ReliefRow, &g_shown.relief }, std::pair{ &FogRow, &g_shown.fog },
                                   std::pair{ &LightLevelRow, &g_shown.lightLevel },
                                   std::pair{ &SmaaRow, &g_shown.smaa } })
        {
            if (id != row->button)
                continue;
            if (auto check = FindChild(self, id))
            {
                *value = Field<uint8_t>(check, Check_Checked) != 0;
                Changed(self);
                if (row == &PathTracingRow && *value)
                    AskNext();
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
        auto setEnabled   = hook::pattern("8A 51 4C 8A 44 24 04 53 8A DA D0 EB 80 E3 01 3A D8 5B 74 22");
        auto setLocalized = hook::pattern("8B 4C 24 04 83 EC 48 85 C9 0F 84 ? ? ? ? 8B 44 24 50 50 E8 ? ? ? ? 85 C0 0F 84 ? ? ? ? 56 8B 70 08 85 F6 0F 84 ? ? ? ? 8B 4C 24 60 8B 54 24 5C");
        auto localize     = hook::pattern("81 EC 04 02 00 00 A1 ? ? ? ? 89 84 24 00 02 00 00 A1 ? ? ? ? 56 8B F0 81 E6 FF 00 00 00");
        auto setFocus     = hook::pattern("56 57 8B F9 8B 4F 24 85 C9 74 05 8B 01");
        auto listSelect   = hook::pattern("51 53 55 56 8B F1 8B 46 6C 57 66 8B BE A8 00 00 00");
        auto listAddItem  = hook::pattern("8B 44 24 08 83 EC 3C 55 8B 6C 24 44");
        auto listLayout   = hook::pattern("83 EC 0C 55 56 57 8B F1 8B 4E 04 33 FF");
        auto listClear    = hook::pattern("51 53 56 8B F1 8B 46 6C 57 8D 7E 68");
        auto msgBox       = hook::pattern("8B 44 24 2C 8B 54 24 28 50 8B 44 24 28");
        auto assignCall   = hook::pattern("56 57 8B 7C 24 0C 57 8B F1 E8 ? ? ? ? 83 C4 04 50 57 8D 4E 28 E8 ? ? ? ? 5F 5E C2 04 00");
        if (findArea.size() != 1 || findChild.size() != 1 || setText.size() != 1 || setEnabled.size() != 1 ||
            setLocalized.size() != 1 || localize.size() != 1 || setFocus.size() != 1 || listSelect.size() != 1 ||
            listAddItem.size() != 1 || listLayout.size() != 1 || assignCall.size() != 1)
            return false;

        g_findArea     = reinterpret_cast<FindArea_t>(findArea.get_first(0));
        g_findChild    = reinterpret_cast<FindChild_t>(findChild.get_first(0));
        g_setText      = reinterpret_cast<SetText_t>(setText.get_first(0));
        g_setEnabled   = reinterpret_cast<SetEnabled_t>(setEnabled.get_first(0));
        g_setLocalized = reinterpret_cast<SetLocalized_t>(setLocalized.get_first(0));
        g_localize     = reinterpret_cast<Localize_t>(localize.get_first(0));
        g_setFocus     = reinterpret_cast<SetFocus_t>(setFocus.get_first(0));
        g_listSelect   = reinterpret_cast<ListSelect_t>(listSelect.get_first(0));
        g_listAddItem  = reinterpret_cast<ListAddItem_t>(listAddItem.get_first(0));
        g_listLayout   = reinterpret_cast<Action_t>(listLayout.get_first(0));
        g_assign       = reinterpret_cast<Assign_t>(injector::GetBranchDestination(assignCall.get_first(0x16)).as_int());
        if (msgBox.size() == 1)
            g_msgBox = reinterpret_cast<MsgBox_t>(msgBox.get_first(0));
        else
            spdlog::error("EnhancedGraphics: message box not found ({}), PATH TRACING is checked without the warning", msgBox.size());
        if (listClear.size() == 1)
            g_listClear = reinterpret_cast<Action_t>(listClear.get_first(0));
        return true;
    }
}

uint32_t EnhancedGraphics_PageId()
{
    return P_EnhancedGraphics;
}

bool EnhancedGraphics_FillVTable(uintptr_t* vtable)
{
    if (!Resolve())
    {
        spdlog::error("EnhancedGraphics: pattern not found, the Graphics page gets no handler");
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

void EnhancedGraphics_Shown(uint8_t* page)
{
    auto self = g_handler;
    if (!self || Field<uint8_t*>(self, Handler_Page) != page)
        return;

    ShowFiles(self);

    // The download's end is shown once: a restart loads the files
    static PtFilesState last = PtFilesState::Missing;
    const auto state = PtFiles_Status().state;
    if (state != last)
    {
        last = state;
        ShowAll(self);
        if (state == PtFilesState::Done && !g_restartOffered)
        {
            g_restartOffered = true;
            g_pendingBox = Box_Restart;
        }
    }

    if (g_pendingBox)
        OpenBox(self, std::exchange(g_pendingBox, 0));
}
