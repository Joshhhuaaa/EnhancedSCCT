#include "stdafx.h"
#include "feature.hpp"
#include "scct_globals.hpp"
#include "direct_connect.hpp"
#include "ip_join.hpp"
#include "menu_navigation.hpp"
#include "version.h"

#include <optional>

// In the LAN games list, Filter opens the IP Join prompt. Connecting searches the LAN list for the
// entered address and joins the matching game through the normal join flow.

constexpr bool bIpJoin = true;

namespace
{
    // Games List (P_MenuRoomListLan) handler: slot 5 of its +8 interface ticks, and slot 0 of its +0x40
    // search listener is called with the search state
    constexpr size_t    LanTickSlot   = 5;
    constexpr size_t    LanFoundSlot  = 0;

    // Server password prompt (P_EnterServerPassword) handler
    constexpr size_t    PromptSize    = 0x58;         // as the game allocates it

    constexpr size_t HandlerSlots    = 19;
    constexpr size_t Slot_OnEvent    = 3;
    constexpr size_t Slot_Initialize = 13;
    constexpr size_t Slot_Uninit     = 14;
    constexpr size_t Slot_Show       = 15;
    constexpr size_t Slot_Bind       = 17;
    constexpr size_t Slot_Localize   = 18;

    constexpr ptrdiff_t Handler_Menus       = 0x14;
    constexpr ptrdiff_t Handler_Package     = 0x34;
    constexpr ptrdiff_t Handler_Page        = 0x38;
    constexpr ptrdiff_t Handler_Initialized = 0x3C;   // bool
    constexpr ptrdiff_t Prompt_Edit         = 0x40;
    constexpr ptrdiff_t Lan_Tick            = 0x08;   // where the tick interface's this points
    constexpr ptrdiff_t Lan_Listener        = 0x40;   // where the search listener's this points
    constexpr ptrdiff_t Lan_List            = 0x48;   // Lst_Server's element
    constexpr ptrdiff_t Menus_Handled       = 0x14;   // bool
    constexpr ptrdiff_t Event_Id            = 0x04;
    constexpr ptrdiff_t Child_Element       = 0x08;
    constexpr ptrdiff_t Edit_Text           = 0x6C;   // wstring
    constexpr ptrdiff_t Edit_Limit          = 0xC4;   // uint16, characters
    constexpr ptrdiff_t List_ItemsBegin     = 0x6C;
    constexpr ptrdiff_t List_ItemsEnd       = 0x70;
    constexpr size_t    List_ItemSize       = 0x3C;
    constexpr ptrdiff_t Item_Session        = 0x1C;
    constexpr ptrdiff_t GameMode_MovieStarted = 0x54; // bool
    constexpr ptrdiff_t GameMode_Coop       = 0x48;   // the handlers each menu choice shows on the way to the Games List
    constexpr ptrdiff_t Coop_Lan            = 0x4C;
    constexpr ptrdiff_t CoopLan_GamesList   = 0x40;
    constexpr ptrdiff_t Coop_Choice         = 0x54;   // bool, cleared by COOP's LAN choice
    constexpr ptrdiff_t Session_Version     = 0x44C;  // the host's co-op version, big-endian
    constexpr ptrdiff_t Session_Address     = 0x4B8;  // wide, the address the host announced
    constexpr ptrdiff_t Interaction_Menus   = 0x40;
    constexpr ptrdiff_t Page_Id             = 0x14;
    constexpr ptrdiff_t Level_NetMode       = 0xA8;
    constexpr ptrdiff_t Controller_Flags    = 0x398;
    constexpr uint32_t  QuitBoxUp           = 0x100;  // set and cleared around the quit box, as Alt+F4 does
    constexpr int       QuitMainBox         = 0x38;   // the pause menu's QUIT TO MAIN MENU box
    constexpr ptrdiff_t GamesList_Lobby     = 0x74;   // the lobby's handler, which a successful join shows

    constexpr int      SearchesFinished = 2;          // the listener's state once a search has filled the list
    constexpr uint16_t InputLimit       = 63;         // host names as well as addresses, as in online_PC.mgm
    constexpr int      MaxSearches      = 3;          // the first may have been sent before the address was set
    constexpr ULONGLONG TimeoutMs       = 20000;
    constexpr int      MaxBacks         = 8;          // pages backed out of in one frame on the way to GAME MODE
    constexpr size_t   Slot_PressState  = 56;         // the interaction's key handling, as a key from the viewport
    constexpr size_t   Slot_ReleaseState = 58;
    constexpr int      IK_Escape        = 0x1B;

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

    constexpr uint32_t P_IPJoin      = Crc32("P_IPJoin");
    constexpr uint32_t B_Filter      = Crc32("B_Filter");
    constexpr uint32_t B_Join        = Crc32("B_Join");
    constexpr uint32_t B_Cancel      = Crc32("B_Cancel");
    constexpr uint32_t E_Input       = Crc32("E_Input");
    constexpr uint32_t L_Title       = Crc32("L_Title");
    constexpr uint32_t L_Instruction = Crc32("L_Instruction");
    // Pages the box waits under: another box would be replaced
    constexpr uint32_t WaitPages[] = { Crc32("P_MsgBox"), Crc32("P_LoadingScreen"), Crc32("P_endmission") };
    constexpr uint32_t P_MsgBox      = Crc32("P_MsgBox");

    constexpr const wchar_t* Package     = L"Localization\\Enhanced";
    constexpr const wchar_t* GamePackage = L"Localization\\PreGame_PC";
    constexpr const wchar_t* MenusPackage = L"Localization\\PreGameMenus";

    // VC7.1 std::wstring, as the game's magma controls hold text
    struct GameWString
    {
        uint32_t allocator;
        union { wchar_t buffer[8]; const wchar_t* pointer; };
        uint32_t size;
        uint32_t capacity;
    };
    static_assert(sizeof(GameWString) == 0x1C);

    // FString
    struct GameFString
    {
        wchar_t* data;
        int32_t  count;
        int32_t  max;
    };

    using Malloc_t       = void*(__thiscall*)(void* malloc, uint32_t size, const wchar_t* tag);
    using Ctor_t         = void*(__thiscall*)(void* self, void* menus);
    using OnEvent_t      = bool(__thiscall*)(void* self, void* event);
    using Initialize_t   = bool(__thiscall*)(void* self, void* package);
    using Action_t       = bool(__thiscall*)(void* self);
    using Show_t         = void(__thiscall*)(void* self, bool show);
    using Tick_t         = uint32_t(__thiscall*)(void* self, int unknown, float seconds);
    using Found_t        = void(__thiscall*)(void* self, int state);
    using StartSearch_t  = bool(__thiscall*)(void* lan);
    using JoinSelected_t = bool(__thiscall*)(void* lan, int unknown);
    using LoadProfile_t  = bool(__thiscall*)(void* gameMode);
    using KeyState_t     = int(__thiscall*)(void* interaction, int key, float delta);
    using FindArea_t     = void*(__thiscall*)(void* package, uint32_t id);
    using FindChild_t    = uint8_t*(__thiscall*)(void* page, uint32_t id);
    using ListSelect_t   = bool(__thiscall*)(void* list, int index, int unknown1, int unknown2);
    using EditSetText_t  = void(__thiscall*)(void* edit, const GameWString* text);
    using ShowProgress_t = void(__thiscall*)(void* menus, bool show, const wchar_t* text, int unused);
    using ShowMessage_t  = bool(__thiscall*)(void* menus, int id, GameFString* title, GameFString* text, int buttons,
                                             int unknown1, void* listener, GameFString* unknown3, GameFString* unknown4,
                                             int unknown5, int unknown6, int unknown7);
    using FStringCtor_t  = void*(__thiscall*)(GameFString* self, const wchar_t* text);
    using FStringDtor_t  = void(__thiscall*)(GameFString* self);
    using SetLocalized_t = bool(__cdecl*)(void* page, uint32_t id, const wchar_t* section, const wchar_t* key,
                                          const wchar_t* package, bool caps);
    using Localize_t     = const wchar_t*(__cdecl*)(const wchar_t* section, const wchar_t* key, const wchar_t* package,
                                                    const wchar_t* language, int unknown, int optional);
    using Level_t        = uint8_t*(__thiscall*)(void* interaction);
    using Controller_t   = uint8_t*(__thiscall*)(void* menus);
    using StopInput_t    = void(__thiscall*)(void* controller);
    using QuitToMenu_t   = void(__thiscall*)(void* menus);

    struct Search
    {
        uint8_t*    lan;
        std::string host;
        int         searches = 0;       // finished without the host's game in the list
        bool        finished = false;   // a search has filled the list since the last look
        ULONGLONG   since = 0;
        bool        invited = false;    // from Steam, whose friend's address is never shown or saved
    };

    uintptr_t g_lanOriginal[HandlerSlots]{};
    uintptr_t g_promptVTable[HandlerSlots]{};
    const uintptr_t* g_promptBase = nullptr;

    void*    g_menus = nullptr;
    uint8_t* g_prompt = nullptr;         // our P_IPJoin handler
    uint8_t* g_lan = nullptr;            // the Games List handler that opened it
    std::optional<Search> g_search;

    std::mutex  g_requestLock;
    std::string g_request;               // a join asked for from outside the menus, started by the Games List tick
    std::string g_requestName;           // and who asked, UTF-8

    uint8_t*  g_gamesList = nullptr;     // the Games List handler while the front-end menus are loaded
    uint8_t*  g_gameMode = nullptr;      // and GAME MODE's
    uint8_t*  g_escapeKept = nullptr;    // the last page Escape did not close, logged once
    std::string g_waiting;               // why the requested join is held, logged when it changes

    template <typename... Args>
    void Waiting(std::format_string<Args...> format, Args&&... args)
    {
        std::string why = std::format(format, std::forward<Args>(args)...);
        if (why != g_waiting)
            spdlog::info("IpJoin: the requested join waits: {}", why);
        g_waiting = std::move(why);
    }
    Initialize_t g_gameModeInitialize = nullptr;
    Action_t     g_gameModeUninitialize = nullptr;
    uint32_t* g_onlineFlag = nullptr;    // 0 for LAN, as COOP's LAN choice sets it

    FindChild_t    g_findChild = nullptr;
    FindArea_t     g_findArea = nullptr;
    SetLocalized_t g_setLocalized = nullptr;
    Localize_t     g_localize = nullptr;
    ListSelect_t   g_listSelect = nullptr;
    Tick_t         g_tick = nullptr;
    Found_t        g_found = nullptr;
    StartSearch_t  g_startSearch = nullptr;    // what REFRESH does
    JoinSelected_t g_joinSelected = nullptr;
    LoadProfile_t  g_loadProfile = nullptr;     // what SOLO and COOP do first
    const uint32_t* g_networkState = nullptr;   // the network library's state; 1, 3 and 5 refuse a join
    Ctor_t         g_promptCtor = nullptr;
    EditSetText_t  g_editSetText = nullptr;
    ShowProgress_t g_showProgress = nullptr;
    ShowMessage_t  g_showMessage = nullptr;
    FStringCtor_t  g_fstringCtor = nullptr;
    FStringDtor_t  g_fstringDtor = nullptr;

    // A requested join in a single-player mission first asks to leave it, with the pause menu's QUIT TO MAIN MENU box
    enum class Leave { None, Asking, Leaving };
    Leave        g_leave = Leave::None;
    uint8_t*     g_leaveMenus = nullptr;
    Level_t      g_level = nullptr;
    Controller_t g_controller = nullptr;
    StopInput_t  g_stopInput = nullptr;
    StopInput_t  g_resumeInput = nullptr;
    QuitToMenu_t g_quitToMenu = nullptr;
    SafetyHookInline g_quitToMenuHook{};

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

    std::wstring Text(const wchar_t* section, const wchar_t* key, const wchar_t* package = Package)
    {
        const wchar_t* text = g_localize(section, key, package, nullptr, 0, 1);
        return text ? text : L"";
    }

    std::wstring Widen(const std::string& text)
    {
        return std::wstring(text.begin(), text.end());
    }

    void ShowMessage(void* menus, std::wstring text, const std::string& host)
    {
        if (auto at = text.find(L"%s"); at != std::wstring::npos)
            text.replace(at, 2, Widen(host));

        auto ctor = g_fstringCtor;
        auto dtor = g_fstringDtor;
        GameFString title{}, body{}, extra1{}, extra2{};
        ctor(&title, Text(L"COMMON", L"MainTitleCooperative", MenusPackage).c_str());   // COOP, as the game's lobby boxes
        ctor(&body, text.c_str());
        ctor(&extra1, L"");
        ctor(&extra2, L"");
        // As the Games List reports a failed join: no reply id, one OK button
        g_showMessage(menus, 0, &title, &body, 2, 1, 0, &extra1, &extra2, 0, 0, 0);
        for (auto* s : { &extra2, &extra1, &body, &title })
            dtor(s);
    }

    // key with who asked for the join, or noName when nothing of the name can be shown
    std::wstring InviteText(const wchar_t* key, const wchar_t* noName)
    {
        std::string who;
        {
            std::lock_guard lock(g_requestLock);
            who = g_requestName;
        }
        std::wstring name(MultiByteToWideChar(CP_UTF8, 0, who.c_str(), -1, nullptr, 0), L'\0');
        MultiByteToWideChar(CP_UTF8, 0, who.c_str(), -1, name.data(), static_cast<int>(name.size()));
        // The menu fonts cover Latin-1 only, as the localization does; symbols in Steam names are dropped
        std::erase_if(name, [](wchar_t c) { return c < 0x20 || c > 0xFF; });
        // Upper case as the box's own text is, a letter whose capital is outside Latin-1 keeps its case
        for (wchar_t& c : name)
        {
            wchar_t upper = c;
            CharUpperBuffW(&upper, 1);
            if (upper <= 0xFF)
                c = upper;
        }
        name.erase(0, name.find_first_not_of(L' '));
        name.erase(name.find_last_not_of(L' ') + 1);

        std::wstring text = Text(L"IPJoin", name.empty() ? noName : key);
        if (auto at = text.find(L"%s"); at != std::wstring::npos)
            text.replace(at, 2, name);
        return text;
    }

    void ShowNotFound(void* menus, const wchar_t* key, const std::string& host, bool invited)
    {
        if (invited)
            ShowMessage(menus, InviteText(L"NotFoundInvite", L"NotFoundInviteNoName"), {});
        else
            ShowMessage(menus, Text(L"IPJoin", key), host);
    }

    void ShowJoining(uint8_t* lan, bool show)
    {
        const std::wstring text = show ? Text(L"COMMON", L"JoiningMsg", MenusPackage) : std::wstring();
        g_showProgress(Field<void*>(lan, Handler_Menus), show, text.c_str(), 0);
    }

    uint8_t* Edit(uint8_t* prompt)
    {
        return Field<uint8_t*>(prompt, Prompt_Edit);
    }

    std::string EditText(uint8_t* edit)
    {
        const auto& text = Field<GameWString>(edit, Edit_Text);
        const wchar_t* data = text.capacity < 8 ? text.buffer : text.pointer;
        std::string narrow;
        for (uint32_t i = 0; data && i < text.size; ++i)
        {
            if (data[i] >= 0x80)
                return {};
            narrow += static_cast<char>(data[i]);
        }
        narrow.erase(0, narrow.find_first_not_of(" \t"));
        narrow.erase(narrow.find_last_not_of(" \t") + 1);
        return narrow;
    }

    void SetEditText(uint8_t* edit, const std::string& value)
    {
        const std::wstring wide = Widen(value);
        GameWString text{};
        text.size = static_cast<uint32_t>(wide.size());
        if (wide.size() < 8)
        {
            std::copy(wide.begin(), wide.end(), text.buffer);
            text.capacity = 7;
        }
        else
        {
            text.pointer = wide.c_str();
            text.capacity = text.size;
        }
        g_editSetText(edit, &text);   // copies it
    }

    void* FindPage(uint8_t* handler)
    {
        auto package = Field<void*>(handler, Handler_Package);
        return package ? g_findArea(package, P_IPJoin) : nullptr;
    }

    // --- Search: after CONNECT, until the host's game is joined or given up on

    int HostRow(uint8_t* lan)
    {
        auto list = Field<uint8_t*>(lan, Lan_List);
        if (!list)
            return -1;

        auto begin = Field<uint8_t*>(list, List_ItemsBegin);
        auto end = Field<uint8_t*>(list, List_ItemsEnd);
        for (int row = 0; begin && begin + (row + 1) * List_ItemSize <= end; ++row)
        {
            auto session = Field<uint8_t*>(begin + row * List_ItemSize, Item_Session);
            if (session && DirectConnect_IsTarget(reinterpret_cast<const wchar_t*>(session + Session_Address)))
                return row;
        }
        return -1;
    }

    void GiveUp(const char* why)
    {
        const Search search = *g_search;
        g_search.reset();
        ShowJoining(search.lan, false);
        spdlog::info("IpJoin: {} not found after {} searches ({})", search.host, search.searches, why);
        ShowNotFound(Field<void*>(search.lan, Handler_Menus), L"NotFound", search.host, search.invited);
    }

    bool NetworkBusy()
    {
        const uint32_t state = g_networkState ? *g_networkState : 0;
        return state == 1 || state == 3 || state == 5;
    }

    void Step()
    {
        auto& search = *g_search;
        if (!search.finished)
        {
            if (GetTickCount64() - search.since > TimeoutMs)
                GiveUp("timed out");
            return;
        }

        // The network library only takes a join once it has left its busy states, a little after the search reports
        if (NetworkBusy() && GetTickCount64() - search.since < TimeoutMs)
            return;

        search.finished = false;
        const int row = HostRow(search.lan);
        if (row < 0)
        {
            if (++search.searches >= MaxSearches)
                return GiveUp("no row");
            g_startSearch(search.lan);
            return;
        }

        uint8_t* lan = search.lan;
        const std::string host = search.host;
        g_search.reset();
        // Read before joining, which empties the list
        const auto session = Field<uint8_t*>(Field<uint8_t*>(Field<uint8_t*>(lan, Lan_List), List_ItemsBegin) + row * List_ItemSize, Item_Session);
        const uint32_t version = _byteswap_ulong(Field<uint32_t>(session, Session_Version));
        g_listSelect(Field<void*>(lan, Lan_List), row, 0, 0);
        // The join shows its own progress, or its own error box, which ours would be left behind
        ShowJoining(lan, false);
        const bool joining = g_joinSelected(lan, 1);
        if (!joining && NET_VERSION != 0 && version != NET_VERSION)
            ShowMessage(Field<void*>(lan, Handler_Menus), Text(L"LOBBY", L"LobbyErrorWrongGameVersion", GamePackage), host);
        spdlog::info("IpJoin: {} is row {} (version {}, network state {}); join {}", host, row, version,
                     g_networkState ? static_cast<int>(*g_networkState) : -1, joining ? "started" : "refused");
    }

    // --- P_IPJoin handler: the password prompt's own, finding our page and doing CONNECT in place of JOIN

    bool __fastcall PromptBind(uint8_t* self, void*)
    {
        auto page = FindPage(self);
        Field<void*>(self, Handler_Page) = page;
        if (!page)
            return false;

        auto input = g_findChild(page, E_Input);
        Field<uint8_t*>(self, Prompt_Edit) = input ? Field<uint8_t*>(input, Child_Element) : nullptr;
        return true;
    }

    bool __fastcall PromptInitialize(uint8_t* self, void*, void* package)
    {
        const bool ok = reinterpret_cast<Initialize_t>(g_promptBase[Slot_Initialize])(self, package);
        if (ok && Edit(self))
            Field<uint16_t>(Edit(self), Edit_Limit) = InputLimit;   // the stock one allows a 15-letter password
        return ok;
    }

    void __fastcall PromptLocalize(uint8_t* self, void*)
    {
        auto page = Field<void*>(self, Handler_Page);
        if (!page)
            return;

        auto set = g_setLocalized;
        set(page, L_Title, L"IPJoin", L"Title", Package, true);
        set(page, L_Instruction, L"IPJoin", L"Instruction", Package, true);
        set(page, B_Join, L"IPJoin", L"Connect", Package, true);
        set(page, B_Cancel, L"CoopCommon", L"CancelCaption", GamePackage, true);
    }

    void StartJoin(uint8_t* lan, const std::string& host, bool invited)
    {
        if (!DirectConnect_SetTarget(host, !invited))
        {
            ShowNotFound(Field<void*>(lan, Handler_Menus), L"NoHost", host, invited);
            return;
        }

        g_search = Search{ lan, host, 0, false, GetTickCount64(), invited };
        ShowJoining(lan, true);
        const bool started = g_startSearch(lan);
        spdlog::info("IpJoin: looking for {} in the LAN list ({})", host, started ? "search started" : "a search is running");
    }

    void Connect(uint8_t* self)
    {
        auto edit = Edit(self);
        const std::string host = edit ? EditText(edit) : std::string();
        if (host.empty() || !g_lan)
            return;

        Slot<Show_t>(g_promptVTable, Slot_Show)(self, false);
        StartJoin(g_lan, host, false);
    }

    bool __fastcall PromptOnEvent(uint8_t* self, void*, uint8_t* event)
    {
        if (Field<uint32_t>(event, Event_Id) == B_Join)
        {
            Connect(self);
            Field<bool>(Field<uint8_t*>(self, Handler_Menus), Menus_Handled) = true;
            return true;
        }

        return reinterpret_cast<OnEvent_t>(g_promptBase[Slot_OnEvent])(self, event);
    }

    uint8_t* CreatePrompt(void* menus)
    {
        auto malloc = scct::GMalloc;
        auto memory = (*reinterpret_cast<Malloc_t**>(malloc))[0](malloc, PromptSize, L"Menus");
        if (!memory)
            return nullptr;

        std::fill_n(static_cast<uint8_t*>(memory), PromptSize, uint8_t{ 0 });
        g_promptCtor(memory, menus);
        *reinterpret_cast<uintptr_t**>(memory) = g_promptVTable;
        return static_cast<uint8_t*>(memory);
    }

    // --- Games List handler slots

    bool __fastcall LanInitialize(uint8_t* self, void*, void* package)
    {
        const bool ok = Slot<Initialize_t>(g_lanOriginal, Slot_Initialize)(self, package);
        if (ok)
            g_gamesList = self;
        if (!ok || !g_findArea(package, P_IPJoin))
            return ok;

        auto menus = Field<void*>(self, Handler_Menus);
        if (!g_prompt || g_menus != menus)
        {
            g_prompt = CreatePrompt(menus);
            g_menus = menus;
        }

        const bool bound = g_prompt && Slot<Initialize_t>(g_promptVTable, Slot_Initialize)(g_prompt, package);
        spdlog::info("IpJoin: P_IPJoin handler {} {}", static_cast<void*>(g_prompt), bound ? "initialized" : "FAILED to initialize");
        return ok;
    }

    bool __fastcall LanUninitialize(uint8_t* self, void*)
    {
        if (g_search)
            ShowJoining(g_search->lan, false);
        g_search.reset();
        if (g_prompt && Field<bool>(g_prompt, Handler_Initialized))
            Slot<Action_t>(g_promptVTable, Slot_Uninit)(g_prompt);
        if (g_gamesList == self)
            g_gamesList = nullptr;
        if (g_lan == self)
            g_lan = nullptr;
        return Slot<Action_t>(g_lanOriginal, Slot_Uninit)(self);
    }

    void __fastcall LanLocalize(uint8_t* self, void*)
    {
        Slot<Action_t>(g_lanOriginal, Slot_Localize)(self);

        auto package = Field<void*>(self, Handler_Package);
        auto page = Field<void*>(self, Handler_Page);
        if (page && package && g_findArea(package, P_IPJoin))
            g_setLocalized(page, B_Filter, L"IPJoin", L"Button", Package, true);
    }

    bool __fastcall LanOnEvent(uint8_t* self, void*, uint8_t* event)
    {
        if (Field<uint32_t>(event, Event_Id) == B_Filter && g_prompt && Field<bool>(g_prompt, Handler_Initialized))
        {
            g_lan = self;
            g_search.reset();
            if (auto edit = Edit(g_prompt))
                SetEditText(edit, DirectConnect_Host());
            Slot<Show_t>(g_promptVTable, Slot_Show)(g_prompt, true);
            Field<bool>(Field<uint8_t*>(self, Handler_Menus), Menus_Handled) = true;
            return true;
        }

        return Slot<OnEvent_t>(g_lanOriginal, Slot_OnEvent)(self, event);
    }

    uint32_t __fastcall LanTick(uint8_t* self, void*, int unknown, float seconds)
    {
        const uint32_t result = g_tick(self, unknown, seconds);
        if (g_search && g_search->lan == self - Lan_Tick)
            Step();
        else if (!g_search)
        {
            std::string host;
            {
                std::lock_guard lock(g_requestLock);
                host = std::exchange(g_request, {});
            }
            if (!host.empty())
            {
                g_lan = self - Lan_Tick;
                StartJoin(g_lan, host, true);
            }
        }
        return result;
    }

    void __fastcall LanFound(uint8_t* self, void*, int state)
    {
        g_found(self, state);
        if (state == SearchesFinished && g_search && g_search->lan == self - Lan_Listener)
            g_search->finished = true;
    }

    bool __fastcall GameModeInitialize(uint8_t* self, void*, void* package)
    {
        const bool ok = g_gameModeInitialize(self, package);
        if (ok)
            g_gameMode = self;
        return ok;
    }

    bool __fastcall GameModeUninitialize(uint8_t* self, void*)
    {
        if (g_gameMode == self)
            g_gameMode = nullptr;
        return g_gameModeUninitialize(self);
    }

    bool BytesAre(uintptr_t at, std::initializer_list<uint8_t> expected)
    {
        return std::equal(expected.begin(), expected.end(), reinterpret_cast<const uint8_t*>(at));
    }

    bool PatchSlot(uintptr_t* slot, uintptr_t expected, uintptr_t replacement)
    {
        DWORD previous = 0;
        if (*slot != expected || !VirtualProtect(slot, sizeof(*slot), PAGE_READWRITE, &previous))
            return false;
        *slot = replacement;
        VirtualProtect(slot, sizeof(*slot), previous, &previous);
        return true;
    }

    // --- The leave box's listener: slot 0 is the YES reply, slot 1 NO

    // Every quit to the main menu, ours or the game's: its travel lands frames later and closes any box then open,
    // which answers ours NO
    void __fastcall QuitToMenu_Hook(void* menus, void*)
    {
        g_leave = Leave::Leaving;
        g_quitToMenuHook.thiscall<void>(menus);
    }

    // Undoes what opening the box did, as the game's Alt+F4 NO does
    void CloseBox()
    {
        auto controller = g_controller(g_leaveMenus);
        Field<uint32_t>(controller, Controller_Flags) &= ~QuitBoxUp;
        g_resumeInput(controller);
    }

    // The quit runs in the state the pause menu's own quit does: after a NO, a quit with the box's state still set
    // never left the mission
    void __fastcall LeaveYes(void*, void*, int)
    {
        g_leave = Leave::Leaving;
        spdlog::info("IpJoin: leaving the mission for the requested join");
        CloseBox();
        g_quitToMenu(g_leaveMenus);
    }

    void __fastcall LeaveNo(void*, void*, int)
    {
        g_leave = Leave::None;
        {
            std::lock_guard lock(g_requestLock);
            g_request.clear();
        }
        CloseBox();
        spdlog::info("IpJoin: stayed in the mission, requested join dropped");
    }

    void __fastcall LeaveOther(void*, void*, int, int, int)
    {
    }

    const void* const g_leaveSlots[] = { reinterpret_cast<const void*>(&LeaveYes), reinterpret_cast<const void*>(&LeaveNo),
                                         reinterpret_cast<const void*>(&LeaveOther) };
    const void* const* g_leaveListener = g_leaveSlots;

    // Stops input and opens the box as the game's Alt+F4 does. In co-op the join waits for the menus as before
    void AskToLeave(void* interaction, uint8_t* top)
    {
        if (g_leave != Leave::None || !g_quitToMenu ||
            std::ranges::find(WaitPages, Field<uint32_t>(top, Page_Id)) != std::end(WaitPages))
            return;

        auto level = g_level(interaction);
        if (!level || Field<uint32_t>(level, Level_NetMode) != 0)
            return;

        auto menus = Field<uint8_t*>(static_cast<uint8_t*>(interaction), Interaction_Menus);
        auto controller = menus ? g_controller(menus) : nullptr;
        if (!controller)
            return;

        Field<uint32_t>(controller, Controller_Flags) |= QuitBoxUp;
        g_stopInput(controller);

        auto ctor = g_fstringCtor;
        auto dtor = g_fstringDtor;
        const std::wstring text = InviteText(L"JoinInvite", L"JoinInviteNoName");

        GameFString title{}, body{}, extra1{}, extra2{};
        ctor(&title, Text(L"CoopCommon", L"JoinCaption", GamePackage).c_str());
        ctor(&body, text.c_str());
        ctor(&extra1, L"");
        ctor(&extra2, L"");
        g_leaveMenus = menus;
        g_leave = Leave::Asking;
        // YES / NO, as the pause menu opens its QUIT TO MAIN MENU box
        g_showMessage(menus, QuitMainBox, &title, &body, 8, 1, &g_leaveListener, &extra1, &extra2, 0, 0, 0);
        for (auto* s : { &extra2, &extra1, &body, &title })
            dtor(s);
        spdlog::info("IpJoin: a join was requested in a mission; asking to leave it");
    }
}

void IpJoin_Request(const std::string& host, const std::string& name)
{
    std::lock_guard lock(g_requestLock);
    g_request = host;
    g_requestName = name;
    spdlog::info("IpJoin: join {} requested; it starts once the Games List is up", host);
}

// A requested join walks the menus to the Games List the way the player would, so leaving the lobby lands there:
// pages above GAME MODE go back on Escape, then COOP, LAN and JOIN GAME as their choices show them
void IpJoin_Advance(void* interaction)
{
    if (g_search)
    {
        Step();
        return;
    }
    {
        std::lock_guard lock(g_requestLock);
        if (g_request.empty())
            return;
    }

    uint8_t* top = MenuNavigation_TopPage(interaction);
    if (!top)
        return;
    // In a lobby, hosted or joined, a second join would hang on JOINING MATCH. The engine's session role is no
    // test: loading a co-op save leaves it 1 back in the menus
    auto lobby = g_gamesList ? Field<uint8_t*>(g_gamesList, GamesList_Lobby) : nullptr;
    if (lobby && MenuNavigation_InStack(interaction, Field<uint8_t*>(lobby, Handler_Page)))
    {
        Waiting("in a co-op lobby");
        return;
    }
    if (MenuNavigation_InMission(interaction))
    {
        AskToLeave(interaction, top);
        return;
    }
    g_leave = Leave::None;
    if (!g_gamesList || !g_gameMode || !g_onlineFlag)
        return;

    auto gameModePage = Field<uint8_t*>(g_gameMode, Handler_Page);
    auto coop = Field<uint8_t*>(g_gameMode, GameMode_Coop);
    auto coopLan = coop ? Field<uint8_t*>(coop, Coop_Lan) : nullptr;
    if (!coopLan || !MenuNavigation_InStack(interaction, gameModePage))
    {
        Waiting("GAME MODE is not in the page stack (top {:08X})", Field<uint32_t>(top, Page_Id));
        return;
    }

    // The Games List's tick joins the request once its page is up, as CONNECT does
    if (top == Field<uint8_t*>(g_gamesList, Handler_Page))
        return;

    // Pages above GAME MODE go back as the player would leave them, through their own handling of Escape. All in one
    // frame while each Escape closes its page at once; a page that does not, or a box one raised, waits a frame
    auto keys = *reinterpret_cast<KeyState_t**>(interaction);
    for (int i = 0; i < MaxBacks && top != gameModePage; ++i)
    {
        if (Field<uint32_t>(top, Page_Id) == P_MsgBox)
            return;
        keys[Slot_PressState](interaction, IK_Escape, 0.0f);
        keys[Slot_ReleaseState](interaction, IK_Escape, 0.0f);
        uint8_t* next = MenuNavigation_TopPage(interaction);
        if (next == top && std::exchange(g_escapeKept, top) != top)
            spdlog::info("IpJoin: page {:08X} is still on top after Escape; the join waits for it to close", Field<uint32_t>(top, Page_Id));
        if (!next || next == top)
            return;
        top = next;
    }
    // GAME MODE is on top under the intro movies too; it starts its own movie once they are over
    if (top != gameModePage || !Field<bool>(g_gameMode, GameMode_MovieStarted))
        return;

    // What GAME MODE's COOP choice, COOP's LAN choice and COOP LAN's JOIN GAME do, in one frame. COOP asks for the
    // co-op movie when its page is shown, and the pages after it and the lobby keep it. The lobby shows the profile's name
    if (!g_loadProfile(g_gameMode))
    {
        std::lock_guard lock(g_requestLock);
        spdlog::error("IpJoin: no profile loaded; {} not joined", std::exchange(g_request, {}));
        return;
    }
    auto show = [](uint8_t* handler) { Slot<Show_t>(*reinterpret_cast<const uintptr_t**>(handler), Slot_Show)(handler, true); };
    Field<bool>(g_gameMode, GameMode_MovieStarted) = false;
    show(coop);
    *g_onlineFlag = 0;
    Field<bool>(coop, Coop_Choice) = false;
    show(coopLan);
    show(Field<uint8_t*>(coopLan, CoopLan_GamesList));
    spdlog::info("IpJoin: on the Games List for the requested join");
}

FEATURE(PreInit, IpJoin)
{
    if (!bIpJoin)
        return;

    struct Patch { size_t slot; void* replacement; };
    const Patch lanPatches[] = {
        { Slot_OnEvent,    reinterpret_cast<void*>(&LanOnEvent) },
        { Slot_Initialize, reinterpret_cast<void*>(&LanInitialize) },
        { Slot_Uninit,     reinterpret_cast<void*>(&LanUninitialize) },
        { Slot_Localize,   reinterpret_cast<void*>(&LanLocalize) },
    };
    const size_t promptSlots[] = { Slot_OnEvent, Slot_Initialize, Slot_Uninit, Slot_Show, Slot_Bind, Slot_Localize };

    auto lanCtor      = hook::pattern("C7 06 ? ? ? ? C7 46 08 ? ? ? ? C7 46 10 ? ? ? ? C7 46 40 ? ? ? ? 89 5E 44 89 5E 48 89 5E 4C");
    auto promptCtor   = hook::pattern("8B 44 24 04 56 50 8B F1 E8 ? ? ? ? C7 06 ? ? ? ? C7 46 08 ? ? ? ? C7 46 10 ? ? ? ? 33 C0 89 46 40 88 46 54");
    auto startSearch  = hook::pattern("56 8B F1 8B 46 50 85 C0 75 62 53 8D 46 40");
    auto joinSelected = hook::pattern("56 8B F1 57 8B 7E 48 8B 47 6C 85 C0");
    auto editSetText  = hook::pattern("8B 44 24 04 83 EC 1C 56 8B F1 66 8B 8E C4 00 00 00");
    auto showProgress = hook::pattern("56 8B F1 8B 86 D0 00 00 00 85 C0 74 77");
    auto showMessage  = hook::pattern("8B 44 24 2C 8B 54 24 28 50 8B 44 24 28");
    auto fstringCtor  = hook::pattern("53 56 8B 74 24 0C 66 83 3E 00 8B D9");
    auto fstringDtor  = hook::pattern("6A FF 68 ? ? ? ? 64 A1 00 00 00 00 50 64 89 25 00 00 00 00 51 56 8B F1 89 74 24 04 33 C0");
    auto findArea     = hook::pattern("8B 41 08 8B 49 0C 3B C1 56 74 13 8B 54 24 08 90 8B 30 39 56 14");
    auto findChild    = hook::pattern("8B 41 08 8B 49 0C 3B C1 56 74 13 8B 54 24 08 90 8B 30 39 56 04");
    auto listSelect   = hook::pattern("51 53 55 56 8B F1 8B 46 6C 57 66 8B BE A8 00 00 00");
    auto setLocalized = hook::pattern("8B 4C 24 04 83 EC 48 85 C9 0F 84 ? ? ? ? 8B 44 24 50 50 E8 ? ? ? ? 85 C0 0F 84 ? ? ? ? 56 8B 70 08 85 F6 0F 84 ? ? ? ? 8B 4C 24 60 8B 54 24 5C");
    auto localize     = hook::pattern("81 EC 04 02 00 00 A1 ? ? ? ? 89 84 24 00 02 00 00 A1 ? ? ? ? 56 8B F0 81 E6 FF 00 00 00");
    if (lanCtor.size() != 1 || promptCtor.size() != 1 || startSearch.size() != 1 || joinSelected.size() != 1 ||
        editSetText.size() != 1 || showProgress.size() != 1 || showMessage.size() != 1 || fstringCtor.size() != 1 ||
        fstringDtor.size() != 1 || findArea.size() != 1 || findChild.size() != 1 || listSelect.size() != 1 ||
        setLocalized.size() != 1 || localize.size() != 1)
    {
        spdlog::error("IpJoin: pattern not found, not installed");
        return;
    }

    g_findArea     = reinterpret_cast<FindArea_t>(findArea.get_first(0));
    g_findChild    = reinterpret_cast<FindChild_t>(findChild.get_first(0));
    g_listSelect   = reinterpret_cast<ListSelect_t>(listSelect.get_first(0));
    g_setLocalized = reinterpret_cast<SetLocalized_t>(setLocalized.get_first(0));
    g_localize     = reinterpret_cast<Localize_t>(localize.get_first(0));
    g_startSearch  = reinterpret_cast<StartSearch_t>(startSearch.get_first(0));
    g_joinSelected = reinterpret_cast<JoinSelected_t>(joinSelected.get_first(0));
    g_promptCtor   = reinterpret_cast<Ctor_t>(promptCtor.get_first(0));
    g_editSetText  = reinterpret_cast<EditSetText_t>(editSetText.get_first(0));
    g_showProgress = reinterpret_cast<ShowProgress_t>(showProgress.get_first(0));
    g_showMessage  = reinterpret_cast<ShowMessage_t>(showMessage.get_first(0));
    g_fstringCtor  = reinterpret_cast<FStringCtor_t>(fstringCtor.get_first(0));
    g_fstringDtor  = reinterpret_cast<FStringDtor_t>(fstringDtor.get_first(0));

    // The Games List constructor stores its vtable, then the tick interface's, then the search listener's
    auto lan = *lanCtor.get_first<uintptr_t*>(2);
    auto lanTickSlot  = *lanCtor.get_first<uintptr_t*>(9) + LanTickSlot;
    auto lanFoundSlot = *lanCtor.get_first<uintptr_t*>(23) + LanFoundSlot;
    auto prompt = *promptCtor.get_first<const uintptr_t*>(15);
    g_promptBase = prompt;

    for (const auto& patch : lanPatches)
    {
        if (!scct::IsExeCode(lan[patch.slot]))
        {
            spdlog::error("IpJoin: Games List vtable slot {} is {:08X}, not the exe's code; not installed", patch.slot, lan[patch.slot]);
            return;
        }
    }
    for (size_t slot : promptSlots)
    {
        if (!scct::IsExeCode(prompt[slot]))
        {
            spdlog::error("IpJoin: password prompt vtable slot {} is {:08X}, not the exe's code; not installed", slot, prompt[slot]);
            return;
        }
    }
    if (!scct::IsExeCode(*lanTickSlot) || !scct::IsExeCode(*lanFoundSlot))
    {
        spdlog::error("IpJoin: Games List tick / search slots not as expected; not installed");
        return;
    }

    std::copy_n(prompt, HandlerSlots, g_promptVTable);
    g_promptVTable[Slot_OnEvent]    = reinterpret_cast<uintptr_t>(&PromptOnEvent);
    g_promptVTable[Slot_Initialize] = reinterpret_cast<uintptr_t>(&PromptInitialize);
    g_promptVTable[Slot_Bind]       = reinterpret_cast<uintptr_t>(&PromptBind);
    g_promptVTable[Slot_Localize]   = reinterpret_cast<uintptr_t>(&PromptLocalize);

    g_tick = reinterpret_cast<Tick_t>(*lanTickSlot);
    g_found = reinterpret_cast<Found_t>(*lanFoundSlot);
    std::copy_n(lan, HandlerSlots, g_lanOriginal);

    DWORD previous = 0;
    if (!VirtualProtect(lan, HandlerSlots * sizeof(uintptr_t), PAGE_READWRITE, &previous))
    {
        spdlog::error("IpJoin: VirtualProtect on the Games List vtable failed ({})", GetLastError());
        return;
    }
    for (const auto& patch : lanPatches)
        lan[patch.slot] = reinterpret_cast<uintptr_t>(patch.replacement);
    VirtualProtect(lan, HandlerSlots * sizeof(uintptr_t), previous, &previous);

    const bool listening = PatchSlot(lanTickSlot, reinterpret_cast<uintptr_t>(g_tick), reinterpret_cast<uintptr_t>(&LanTick)) &&
                           PatchSlot(lanFoundSlot, reinterpret_cast<uintptr_t>(g_found), reinterpret_cast<uintptr_t>(&LanFound));
    if (listening)
        spdlog::info("IpJoin: Games List FILTER opens IP JOIN");
    else
        spdlog::error("IpJoin: Games List tick / search slots could not be patched; IP JOIN opens but cannot find the game");

    // The in-game menus' Alt+F4 case, the controller's stop-input push and pop, and the pause menu's YES to QUIT TO MAIN MENU
    auto quitBox    = hook::pattern("8B 4E 04 85 C9 74 07 E8 ? ? ? ? EB 02 33 C0 8B 88 A8 00 00 00 85 C9 74 2F E8 ? ? ? ? 8D 54 24 0C 66 0F B6 C8 52 6A 0D 66 89 4C 24 18 89 7C 24 14 E8 ? ? ? ? 83 C4 08 5F 5E B0 01 5D 81 C4 48 01 00 00 C2 0C 00 8B CE E8 ? ? ? ? 8B A8 98 03 00 00 81 CD 00 01 00 00");
    auto stopInput  = hook::pattern("8B 91 B4 05 00 00 85 D2 B8 40 00 00 00 74 12 84 81 98 03 00 00 75 0A C7 81 B4 05 00 00 00 00 00 00 FF 81 B4 05 00 00 09 81 98 03 00 00 C3 CC CC 8B 81 B4 05 00 00 85 C0 7E 10");
    auto quitToMenu = hook::pattern("8B 44 24 04 83 F8 38 75 0B 8B 49 30 E8 ? ? ? ? C2 04 00 3D 19 05 00 00 75 F6");
    if (quitBox.size() == 1 && stopInput.size() == 1 && quitToMenu.size() == 1)
    {
        g_level      = reinterpret_cast<Level_t>(injector::GetBranchDestination(quitBox.get_first(7)).as_int());
        g_controller = reinterpret_cast<Controller_t>(injector::GetBranchDestination(quitBox.get_first(0x4B)).as_int());
        g_stopInput  = reinterpret_cast<StopInput_t>(stopInput.get_first(0));
        g_resumeInput = reinterpret_cast<StopInput_t>(stopInput.get_first(0x30));
        g_quitToMenu = reinterpret_cast<QuitToMenu_t>(injector::GetBranchDestination(quitToMenu.get_first(0xC)).as_int());
        g_quitToMenuHook = safetyhook::create_inline(reinterpret_cast<void*>(g_quitToMenu), reinterpret_cast<void*>(QuitToMenu_Hook));
        if (g_quitToMenuHook)
            spdlog::info("IpJoin: a requested join in a single-player mission asks to leave it");
        else
        {
            g_quitToMenu = nullptr;
            spdlog::error("IpJoin: quit to main menu hook failed; a requested join in a mission waits for the menus");
        }
    }
    else
        spdlog::error("IpJoin: quit box pattern not found; a requested join in a mission waits for the menus");

    // COOP's LAN choice clears the online flag before showing the LAN pages
    auto lanChoice = hook::pattern("89 1D ? ? ? ? 8B 4E 4C 88 5E 54 8B 11 6A 01 FF 52 3C");
    // The network join's busy check, after its online-flag compare (DirectConnect hooks the function's start)
    auto joinState = hook::pattern("8B 86 BC 08 00 00 3B C1 57 75 5C 8B 0D ? ? ? ? 8B 3D ? ? ? ? 51 68 ? ? ? ? FF D7 85 C0 74 0B 68 ? ? ? ? FF 15 ? ? ? ? A1 ? ? ? ? 32 DB 83 F8 01 74 0C 83 F8 03");
    if (joinState.size() == 1)
        g_networkState = *joinState.get_first<const uint32_t*>(0x2F);
    else
        spdlog::error("IpJoin: network state not found; a join may be refused right after its search");

    auto gameModeCtor = hook::pattern("C7 06 ? ? ? ? C7 46 08 ? ? ? ? C7 46 10 ? ? ? ? 33 DB 89 5E 40 8B 0D ? ? ? ? 8B 01 68 ? ? ? ? 6A 58 FF 10 3B C3 74 0A 57 8B C8");
    auto loadProfile  = hook::pattern("83 EC 3C 53 56 8B F1 8B 46 14 8B 48 04 85 C9 74 07 E8 ? ? ? ? EB 02 33 C0 8B 88 D4 01 00 00 8D 44 24 08 50");
    auto gameMode = gameModeCtor.size() == 1 ? *gameModeCtor.get_first<uintptr_t*>(2) : nullptr;
    if (lanChoice.size() == 1 && loadProfile.size() == 1 && gameMode &&
        scct::IsExeCode(gameMode[Slot_Initialize]) && scct::IsExeCode(gameMode[Slot_Uninit]))
    {
        g_gameModeInitialize = reinterpret_cast<Initialize_t>(gameMode[Slot_Initialize]);
        g_gameModeUninitialize = reinterpret_cast<Action_t>(gameMode[Slot_Uninit]);
        if (!PatchSlot(&gameMode[Slot_Initialize], gameMode[Slot_Initialize], reinterpret_cast<uintptr_t>(&GameModeInitialize)) ||
            !PatchSlot(&gameMode[Slot_Uninit], gameMode[Slot_Uninit], reinterpret_cast<uintptr_t>(&GameModeUninitialize)))
        {
            spdlog::error("IpJoin: GAME MODE vtable could not be patched; a requested join waits for the Games List");
            return;
        }
        g_loadProfile = reinterpret_cast<LoadProfile_t>(loadProfile.get_first(0));
        g_onlineFlag = *lanChoice.get_first<uint32_t*>(2);
        spdlog::info("IpJoin: a requested join walks the menus to the Games List from any menu page");
    }
    else
        spdlog::error("IpJoin: pattern not found; a requested join waits for the Games List");
}
