#include "stdafx.h"
#include "feature.hpp"
#include "scct_globals.hpp"
#include "voice_chat.hpp"

// P_VoiceOptions is opened as a popup from the Sounds page, like the game's shader options popup. The button
// exists only when Voice Chat is enabled. The popup uses the game's page handler with the unused subclass slots
// replaced here.

constexpr bool bVoiceOptions = true;

namespace
{
    // Sounds page handler
    constexpr size_t    SoundSlots = 24;

    // The game's page handler base
    constexpr size_t    PageSlots     = 19;
    constexpr size_t    PageSize      = 0x40;         // the base's fields end at +0x40


    constexpr size_t Slot_OnEvent    = 3;    // thiscall(event) -> bool, RET 4
    constexpr size_t Slot_Initialize = 13;   // thiscall(package) -> bool, RET 4
    constexpr size_t Slot_Uninit     = 14;   // thiscall() -> bool
    constexpr size_t Slot_Bind       = 17;   // thiscall() -> bool
    constexpr size_t Slot_Localize   = 18;   // thiscall()
    constexpr size_t Slot_Refresh    = 21;   // thiscall()
    constexpr size_t Slot_Defaults   = 22;   // thiscall()

    constexpr ptrdiff_t Handler_Menus       = 0x14;
    constexpr ptrdiff_t Handler_Package     = 0x34;
    constexpr ptrdiff_t Handler_Page        = 0x38;
    constexpr ptrdiff_t Handler_Initialized = 0x3C;   // bool
    constexpr ptrdiff_t Sound_VoiceOn       = 0x70;   // the page's unsaved Voice Chat
    constexpr ptrdiff_t Sound_VoiceUsable   = 0x78;   // byte, whether voice can start at all
    constexpr ptrdiff_t Menus_Handled       = 0x14;   // bool
    constexpr ptrdiff_t Event_Id            = 0x04;
    constexpr ptrdiff_t Child_Element       = 0x08;
    constexpr ptrdiff_t Child_Flags         = 0x18;   // bit 0 visible
    constexpr ptrdiff_t Check_Checked       = 0x50;   // byte, a checkbox child's state after the click
    constexpr size_t    Check_SetChecked    = 0x1C / sizeof(void*);   // checkbox child vtable, thiscall(bool)
    constexpr ptrdiff_t Button_Label        = 0x28;   // wstring
    constexpr ptrdiff_t List_ItemsBegin     = 0x6C;
    constexpr ptrdiff_t List_ItemsEnd       = 0x70;
    constexpr size_t    List_ItemSize       = 0x3C;
    constexpr ptrdiff_t List_Rows           = 0xA6;   // byte, rows shown
    constexpr ptrdiff_t List_Selected       = 0xA8;   // short
    constexpr ptrdiff_t List_B6             = 0xB6;   // set on the game's dropdown lists; set alike

    constexpr size_t ListRows = 4;                    // as the resolution list it is copied from, then it scrolls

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

    constexpr uint32_t P_VoiceOptions    = Crc32("P_VoiceOptions");
    constexpr uint32_t B_VoiceOptions    = Crc32("B_VoiceOptions");
    constexpr uint32_t B_Voice           = Crc32("B_Voice");
    constexpr uint32_t L_Title           = Crc32("L_Title");
    constexpr uint32_t B_Accept          = Crc32("B_Accept");
    constexpr uint32_t L_Microphone      = Crc32("L_Microphone");
    constexpr uint32_t B_Microphone      = Crc32("B_Microphone");
    constexpr uint32_t Lst_Microphone    = Crc32("Lst_Microphone");
    constexpr uint32_t Slider_Microphone = Crc32("Slider_Microphone");
    constexpr uint32_t B_VoiceCatchAll   = Crc32("B_VoiceCatchAll");
    constexpr uint32_t L_PushToTalk      = Crc32("L_PushToTalk");
    constexpr uint32_t B_PushToTalk      = Crc32("B_PushToTalk");
    constexpr uint32_t L_PushToTalkValue = Crc32("L_PushToTalkValue");
    constexpr uint32_t L_PushToTalkHint  = Crc32("L_PushToTalkHint");

    constexpr const wchar_t* Package     = L"Localization\\Enhanced";
    constexpr const wchar_t* Section     = L"VoiceOptions";
    constexpr const wchar_t* GamePackage = L"Localization\\PreGame_PC";
    constexpr const wchar_t* GameSection = L"MenuSettings";

    using Malloc_t       = void*(__thiscall*)(void* malloc, uint32_t size, const wchar_t* tag);
    using Ctor_t         = void*(__thiscall*)(void* self, void* menus);
    using OnEvent_t      = bool(__thiscall*)(void* self, void* event);
    using Initialize_t   = bool(__thiscall*)(void* self, void* package);
    using Bool_t         = bool(__thiscall*)(void* self);
    using Action_t       = void(__thiscall*)(void* self);
    using FindArea_t     = void*(__thiscall*)(void* package, uint32_t id);
    using FindChild_t    = uint8_t*(__thiscall*)(void* page, uint32_t id);
    using SetFocus_t     = void(__thiscall*)(void* page, void* child);
    using SetEnabled_t   = void(__thiscall*)(void* child, bool enabled);
    using ListAddItem_t  = void(__thiscall*)(void* list, const wchar_t* text, int unknown);
    using ListSelect_t   = bool(__thiscall*)(void* list, int index, int unknown1, int unknown2);
    using Assign_t       = void*(__thiscall*)(void* string, const wchar_t* text, size_t length);
    using SetText_t      = void(__thiscall*)(void* element, const wchar_t* text);
    using SetChecked_t   = void(__thiscall*)(void* child, bool checked);
    using SetLocalized_t = bool(__cdecl*)(void* page, uint32_t id, const wchar_t* section, const wchar_t* key,
                                          const wchar_t* package, bool caps);
    using Localize_t     = const wchar_t*(__cdecl*)(const wchar_t* section, const wchar_t* key, const wchar_t* package,
                                                    const wchar_t* language, int unknown, int optional);

    uintptr_t g_soundOriginal[SoundSlots]{};
    uintptr_t g_popupVTable[PageSlots]{};
    Ctor_t           g_pageCtor = nullptr;   // the page handler base's, thiscall(this, menus), RET 4
    const uintptr_t* g_pageVTbl = nullptr;

    void*    g_menus = nullptr;
    uint8_t* g_popup = nullptr;
    std::vector<std::string> g_devices;   // the list's rows: "" (the Windows default), then each device

    FindChild_t    g_findChild = nullptr;      // thiscall(page, id), RET 4
    FindArea_t     g_findArea = nullptr;       // thiscall(package, id), RET 4
    SetText_t      g_setText = nullptr;        // thiscall(text element, text), RET 4
    SetLocalized_t g_setLocalized = nullptr;   // cdecl(page, id, section, key, package, caps)
    Localize_t     g_localize = nullptr;       // cdecl(section, key, package, 0, 0, 1)
    SetFocus_t     g_setFocus = nullptr;       // thiscall(page, child), RET 4
    ListSelect_t   g_listSelect = nullptr;     // thiscall(list, index, 0, 0), RET 0C
    ListAddItem_t  g_listAddItem = nullptr;    // thiscall(list, text, 0), RET 8
    Action_t       g_listLayout = nullptr;     // thiscall(list)
    SetEnabled_t   g_setEnabled = nullptr;     // thiscall(child, enabled), RET 4
    Action_t       g_listClear = nullptr;      // thiscall(list)
    Assign_t       g_assign = nullptr;         // thiscall(wstring, text, length), RET 8

    template <typename T>
    T& Field(uint8_t* object, ptrdiff_t offset)
    {
        return *reinterpret_cast<T*>(object + offset);
    }

    template <typename Fn>
    Fn Slot(const uintptr_t* vtable, size_t slot)
    {
        return reinterpret_cast<Fn>(vtable[slot]);
    }

    const uintptr_t* PageBase()
    {
        return g_pageVTbl;
    }

    const wchar_t* Text(const wchar_t* section, const wchar_t* key, const wchar_t* package = Package)
    {
        return g_localize(section, key, package, nullptr, 0, 1);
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
        return child && (Field<uint8_t>(child, Child_Flags) & 1);
    }

    void Show(uint8_t* child, bool visible)
    {
        if (child)
            Field<uint8_t>(child, Child_Flags) = static_cast<uint8_t>((Field<uint8_t>(child, Child_Flags) & ~1) | (visible ? 1 : 0));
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

    // Device names are UTF-8; the game's menus are in capitals
    std::wstring DeviceText(const std::string& name)
    {
        if (name.empty())
            return Text(Section, L"WindowsDefault");

        std::wstring wide(MultiByteToWideChar(CP_UTF8, 0, name.data(), static_cast<int>(name.size()), nullptr, 0), L'\0');
        MultiByteToWideChar(CP_UTF8, 0, name.data(), static_cast<int>(name.size()), wide.data(), static_cast<int>(wide.size()));
        CharUpperBuffW(wide.data(), static_cast<DWORD>(wide.size()));
        return wide;
    }

    // --- The popup

    void ShowDevice(uint8_t* self)
    {
        const std::string current = VoiceChat_InputDevice();
        if (auto button = Element(FindChild(self, B_Microphone)))
        {
            const std::wstring text = DeviceText(current);
            g_assign(button + Button_Label, text.c_str(), text.size());
        }

        auto found = std::find(g_devices.begin(), g_devices.end(), current);
        if (auto list = Element(FindChild(self, Lst_Microphone)); list && found != g_devices.end())
            g_listSelect(list, static_cast<int>(found - g_devices.begin()), 0, 0);
    }

    // Devices come and go, so the list is made again each time it opens
    void FillList(uint8_t* self)
    {
        auto list = Element(FindChild(self, Lst_Microphone));
        if (!list)
            return;

        g_devices = { std::string() };
        for (auto& name : VoiceChat_RecordingDevices())
            g_devices.push_back(std::move(name));

        g_listClear(list);
        for (const auto& name : g_devices)
            g_listAddItem(list, DeviceText(name).c_str(), 0);
        Field<uint8_t>(list, List_B6) = 1;
        Field<uint8_t>(list, List_Rows) = static_cast<uint8_t>(std::min(g_devices.size(), ListRows));
        g_listLayout(list);
        ShowDevice(self);
    }

    void ShowPushToTalk(uint8_t* self)
    {
        const bool on = VoiceChat_PushToTalkEnabled();
        if (auto check = FindChild(self, B_PushToTalk); check && (Field<uint8_t>(check, Check_Checked) != 0) != on)
            reinterpret_cast<SetChecked_t>((*reinterpret_cast<uintptr_t**>(check))[Check_SetChecked])(check, on);

        if (auto value = Element(FindChild(self, L_PushToTalkValue)))
            g_setText(value, Text(GameSection, on ? L"ON" : L"OFF", GamePackage));
    }

    void ShowList(uint8_t* self, bool open)
    {
        Show(FindChild(self, B_VoiceCatchAll), open);
        Show(FindChild(self, Lst_Microphone), open);
        Show(FindChild(self, Slider_Microphone), open && g_devices.size() > ListRows);
    }

    void Reset(uint8_t* self)
    {
        ShowList(self, false);
        FillList(self);
        ShowPushToTalk(self);
    }

    bool __fastcall PopupBind(uint8_t* self, void*)
    {
        auto package = Field<void*>(self, Handler_Package);
        Field<void*>(self, Handler_Page) = package ? g_findArea(package, P_VoiceOptions) : nullptr;
        return Field<void*>(self, Handler_Page) != nullptr;
    }

    void __fastcall PopupLocalize(uint8_t* self, void*)
    {
        auto page = Field<void*>(self, Handler_Page);
        if (!page)
            return;

        auto set = g_setLocalized;
        set(page, L_Title, Section, L"Title", Package, true);
        set(page, L_Microphone, Section, L"Microphone", Package, true);
        set(page, L_PushToTalk, Section, L"PushToTalk", Package, true);
        set(page, L_PushToTalkHint, Section, L"PushToTalkHint", Package, true);
        set(page, B_Accept, GameSection, L"AcceptShaderOptions", GamePackage, true);
    }

    bool __fastcall PopupInitialize(uint8_t* self, void*, void* package)
    {
        if (Field<bool>(self, Handler_Initialized))
            return true;

        const bool ok = Slot<Initialize_t>(PageBase(), Slot_Initialize)(self, package);
        Field<bool>(self, Handler_Initialized) = ok;
        if (ok)
            Reset(self);
        return ok;
    }

    bool __fastcall PopupUninitialize(uint8_t* self, void*)
    {
        if (Field<bool>(self, Handler_Initialized))
        {
            Slot<Bool_t>(PageBase(), Slot_Uninit)(self);
            Field<bool>(self, Handler_Initialized) = false;
        }
        return true;
    }

    bool __fastcall PopupOnEvent(uint8_t* self, void*, uint8_t* event)
    {
        const uint32_t id = Field<uint32_t>(event, Event_Id);
        auto list = FindChild(self, Lst_Microphone);

        // As the game's own dropdowns: the button toggles the list, a pick or the catch-all closes it
        if (id == B_Microphone)
        {
            const bool open = !Shown(list);
            if (open)
                FillList(self);
            ShowList(self, open);
            Focus(self, open ? list : FindChild(self, B_Microphone));
            Handled(self, false);
            return false;
        }

        if (id == Lst_Microphone || id == B_VoiceCatchAll)
        {
            ShowList(self, false);
            Focus(self, FindChild(self, B_Microphone));

            const short index = list ? Field<short>(Element(list), List_Selected) : -1;
            if (id == Lst_Microphone && index >= 0 && static_cast<size_t>(index) < g_devices.size())
            {
                VoiceChat_SetInputDevice(g_devices[index]);
                ShowDevice(self);
            }
            Handled(self, false);
            return false;
        }

        if (id == B_PushToTalk)
        {
            if (auto check = FindChild(self, B_PushToTalk))
                VoiceChat_SetPushToTalk(Field<uint8_t>(check, Check_Checked) != 0);
            ShowPushToTalk(self);
            Handled(self, true);
            return true;
        }

        return Slot<OnEvent_t>(PageBase(), Slot_OnEvent)(self, event);
    }

    uint8_t* CreatePopup(void* menus)
    {
        auto malloc = scct::GMalloc;
        auto memory = (*reinterpret_cast<Malloc_t**>(malloc))[0](malloc, PageSize, L"Menus");
        if (!memory)
            return nullptr;

        std::fill_n(static_cast<uint8_t*>(memory), PageSize, uint8_t{ 0 });
        g_pageCtor(memory, menus);
        *reinterpret_cast<uintptr_t**>(memory) = g_popupVTable;
        return static_cast<uint8_t*>(memory);
    }

    // --- Sounds page

    void ShowButton(uint8_t* sound)
    {
        auto button = FindChild(sound, B_VoiceOptions);
        if (!button)
            return;

        const bool on = Field<uint8_t>(sound, Sound_VoiceUsable) != 0 && Field<uint32_t>(sound, Sound_VoiceOn) != 0;
        g_setEnabled(button, on);   // hidden, and out of keyboard navigation too
        Show(button, on);
    }

    bool __fastcall SoundInitialize(uint8_t* self, void*, void* package)
    {
        const bool ok = Slot<Initialize_t>(g_soundOriginal, Slot_Initialize)(self, package);
        if (!ok || !package || !g_findArea(package, P_VoiceOptions))
            return ok;

        auto menus = Field<void*>(self, Handler_Menus);
        if (!g_popup || g_menus != menus)
        {
            g_popup = CreatePopup(menus);
            g_menus = menus;
        }

        const bool bound = g_popup && Slot<Initialize_t>(g_popupVTable, Slot_Initialize)(g_popup, package);
        spdlog::info("VoiceOptions: P_VoiceOptions handler {} {}", static_cast<void*>(g_popup), bound ? "initialized" : "FAILED to initialize");
        ShowButton(self);
        return ok;
    }

    bool __fastcall SoundUninitialize(uint8_t* self, void*)
    {
        if (g_popup)
            PopupUninitialize(g_popup, nullptr);
        return Slot<Bool_t>(g_soundOriginal, Slot_Uninit)(self);
    }

    void __fastcall SoundLocalize(uint8_t* self, void*)
    {
        Slot<Action_t>(g_soundOriginal, Slot_Localize)(self);
        if (auto page = Field<void*>(self, Handler_Page))
            g_setLocalized(page, B_VoiceOptions, Section, L"Button", Package, true);
    }

    void __fastcall SoundRefresh(uint8_t* self, void*)
    {
        Slot<Action_t>(g_soundOriginal, Slot_Refresh)(self);
        ShowButton(self);
    }

    void __fastcall SoundDefaults(uint8_t* self, void*)
    {
        Slot<Action_t>(g_soundOriginal, Slot_Defaults)(self);
        ShowButton(self);
    }

    bool __fastcall SoundOnEvent(uint8_t* self, void*, uint8_t* event)
    {
        const uint32_t id = Field<uint32_t>(event, Event_Id);
        if (id == B_VoiceOptions && g_popup && Field<bool>(g_popup, Handler_Initialized))
            Reset(g_popup);

        const bool result = Slot<OnEvent_t>(g_soundOriginal, Slot_OnEvent)(self, event);
        if (id == B_Voice)
            ShowButton(self);
        return result;
    }
}

FEATURE(PreInit, VoiceOptions)
{
    if (!bVoiceOptions)
        return;

    struct Patch { size_t slot; void* replacement; };
    const Patch soundPatches[] = {
        { Slot_OnEvent,    reinterpret_cast<void*>(&SoundOnEvent) },
        { Slot_Initialize, reinterpret_cast<void*>(&SoundInitialize) },
        { Slot_Uninit,     reinterpret_cast<void*>(&SoundUninitialize) },
        { Slot_Localize,   reinterpret_cast<void*>(&SoundLocalize) },
        { Slot_Refresh,    reinterpret_cast<void*>(&SoundRefresh) },
        { Slot_Defaults,   reinterpret_cast<void*>(&SoundDefaults) },
    };

    auto soundDtor    = hook::pattern("C7 06 ? ? ? ? C7 46 08 ? ? ? ? C7 46 10 ? ? ? ? 74 26 89 5E 44 89 5E 54");
    auto pageCtor     = hook::pattern("56 8B F1 E8 ? ? ? ? 8B 44 24 08 C7 46 10 ? ? ? ? 50 8D 4E 18 C7 06 ? ? ? ? C7 46 08 ? ? ? ? C7 46 10 ? ? ? ? 89 46 14 E8 ? ? ? ? 33 C0 89 46 34 89 46 38");
    auto pureCall     = hook::pattern("A1 ? ? ? ? 85 C0 74 02 FF D0 6A 19");
    auto findChild    = hook::pattern("8B 41 08 8B 49 0C 3B C1 56 74 13 8B 54 24 08 90 8B 30 39 56 04");
    auto findArea     = hook::pattern("8B 41 08 8B 49 0C 3B C1 56 74 13 8B 54 24 08 90 8B 30 39 56 14");
    auto setText      = hook::pattern("56 57 8B 7C 24 0C 57 8B F1 E8 ? ? ? ? 83 C4 04 50 57 8D 4E 38");
    auto setLocalized = hook::pattern("8B 4C 24 04 83 EC 48 85 C9 0F 84 ? ? ? ? 8B 44 24 50 50 E8 ? ? ? ? 85 C0 0F 84 ? ? ? ? 56 8B 70 08 85 F6 0F 84 ? ? ? ? 8B 4C 24 60 8B 54 24 5C");
    auto localize     = hook::pattern("81 EC 04 02 00 00 A1 ? ? ? ? 89 84 24 00 02 00 00 A1 ? ? ? ? 56 8B F0 81 E6 FF 00 00 00");
    auto setFocus     = hook::pattern("56 57 8B F9 8B 4F 24 85 C9 74 05 8B 01");
    auto listSelect   = hook::pattern("51 53 55 56 8B F1 8B 46 6C 57 66 8B BE A8 00 00 00");
    auto listAddItem  = hook::pattern("8B 44 24 08 83 EC 3C 55 8B 6C 24 44");
    auto listLayout   = hook::pattern("83 EC 0C 55 56 57 8B F1 8B 4E 04 33 FF");
    auto setEnabled   = hook::pattern("8A 51 4C 8A 44 24 04 53 8A DA D0 EB");
    auto listClear    = hook::pattern("51 53 56 8B F1 8B 46 6C 57 8D 7E 68");
    auto assignCall   = hook::pattern("56 57 8B 7C 24 0C 57 8B F1 E8 ? ? ? ? 83 C4 04 50 57 8D 4E 28 E8 ? ? ? ? 5F 5E C2 04 00");
    if (soundDtor.size() != 1 || pageCtor.size() != 1 || pureCall.size() != 1 || findChild.size() != 1 ||
        findArea.size() != 1 || setText.size() != 1 || setLocalized.size() != 1 || localize.size() != 1 ||
        setFocus.size() != 1 || listSelect.size() != 1 || listAddItem.size() != 1 || listLayout.size() != 1 ||
        setEnabled.size() != 1 || listClear.size() != 1 || assignCall.size() != 1)
    {
        spdlog::error("VoiceOptions: pattern not found, not installed");
        return;
    }

    g_findChild    = reinterpret_cast<FindChild_t>(findChild.get_first(0));
    g_findArea     = reinterpret_cast<FindArea_t>(findArea.get_first(0));
    g_setText      = reinterpret_cast<SetText_t>(setText.get_first(0));
    g_setLocalized = reinterpret_cast<SetLocalized_t>(setLocalized.get_first(0));
    g_localize     = reinterpret_cast<Localize_t>(localize.get_first(0));
    g_setFocus     = reinterpret_cast<SetFocus_t>(setFocus.get_first(0));
    g_listSelect   = reinterpret_cast<ListSelect_t>(listSelect.get_first(0));
    g_listAddItem  = reinterpret_cast<ListAddItem_t>(listAddItem.get_first(0));
    g_listLayout   = reinterpret_cast<Action_t>(listLayout.get_first(0));
    g_setEnabled   = reinterpret_cast<SetEnabled_t>(setEnabled.get_first(0));
    g_listClear    = reinterpret_cast<Action_t>(listClear.get_first(0));
    g_assign       = reinterpret_cast<Assign_t>(injector::GetBranchDestination(assignCall.get_first(0x16)).as_int());
    g_pageCtor = reinterpret_cast<Ctor_t>(pageCtor.get_first(0));
    g_pageVTbl = *pageCtor.get_first<const uintptr_t*>(25);

    // The Sounds handler's destructor puts its vtable back
    auto sound = *soundDtor.get_first<uintptr_t*>(2);
    for (const auto& patch : soundPatches)
    {
        if (!scct::IsExeCode(sound[patch.slot]))
        {
            spdlog::error("VoiceOptions: Sounds vtable slot {} is {:08X}, not the exe's code; not installed", patch.slot, sound[patch.slot]);
            return;
        }
    }

    // The popup inherits the base's OnEvent, Initialize and Uninit; Bind is pure there
    for (size_t slot : { Slot_OnEvent, Slot_Initialize, Slot_Uninit })
    {
        if (!scct::IsExeCode(PageBase()[slot]))
        {
            spdlog::error("VoiceOptions: page handler vtable slot {} is {:08X}, not the exe's code; not installed", slot, PageBase()[slot]);
            return;
        }
    }
    if (PageBase()[Slot_Bind] != reinterpret_cast<uintptr_t>(pureCall.get_first(0)))
    {
        spdlog::error("VoiceOptions: page handler vtable slot {} is {:08X}, not _purecall; not installed", Slot_Bind, PageBase()[Slot_Bind]);
        return;
    }


    std::copy_n(PageBase(), PageSlots, g_popupVTable);
    g_popupVTable[Slot_OnEvent]    = reinterpret_cast<uintptr_t>(&PopupOnEvent);
    g_popupVTable[Slot_Initialize] = reinterpret_cast<uintptr_t>(&PopupInitialize);
    g_popupVTable[Slot_Uninit]     = reinterpret_cast<uintptr_t>(&PopupUninitialize);
    g_popupVTable[Slot_Bind]       = reinterpret_cast<uintptr_t>(&PopupBind);
    g_popupVTable[Slot_Localize]   = reinterpret_cast<uintptr_t>(&PopupLocalize);

    DWORD previous = 0;
    if (!VirtualProtect(sound, SoundSlots * sizeof(uintptr_t), PAGE_READWRITE, &previous))
    {
        spdlog::error("VoiceOptions: VirtualProtect on the Sounds vtable failed ({})", GetLastError());
        return;
    }
    std::copy_n(sound, SoundSlots, g_soundOriginal);
    for (const auto& patch : soundPatches)
        sound[patch.slot] = reinterpret_cast<uintptr_t>(patch.replacement);
    VirtualProtect(sound, SoundSlots * sizeof(uintptr_t), previous, &previous);
    spdlog::info("VoiceOptions: Sounds handler slots patched");
}
