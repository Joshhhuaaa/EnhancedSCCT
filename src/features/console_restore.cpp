#include "stdafx.h"
#include "config.hpp"
#include "elite_difficulty.hpp"
#include "feature.hpp"
#include "scct_globals.hpp"

// Page Up switches between the cheats ghost (fly through walls) and walk, as if typed in the console.
// SCCT removed the Console object but kept the class, so it is created on the first tilde and toggled
// with exec Type(). In co-op sessions, keys reaching interactions are lockstep-replayed on both machines,
// so the console is disabled to avoid consuming simulation input.

static Config::Value bEnableConsole("Debug", "EnableConsole", false);

namespace
{
    // Script member order of Engine.InteractionMaster and Engine.Interaction, read back on a running game.
    constexpr ptrdiff_t IMaster_Client             = 0x28;
    constexpr ptrdiff_t IMaster_Console            = 0x30;
    constexpr ptrdiff_t Interaction_Flags          = 0x28;
    constexpr ptrdiff_t Interaction_ViewportOwner  = 0x2C;
    constexpr ptrdiff_t Viewport_Console           = 0x34;

    // Declaration order; the console is visible only while typing.
    constexpr uint32_t Interaction_bActive  = 0x1;
    constexpr uint32_t Interaction_bVisible = 0x2;

    // The test CauseInputEvent makes before sending an event to the session instead of handling it.
    constexpr ptrdiff_t Client_Engine              = 0x28;
    constexpr ptrdiff_t Engine_bOnline             = 0xA4;
    constexpr ptrdiff_t Engine_bMultiplayer        = 0xA8;
    constexpr ptrdiff_t Engine_bRecordReplay       = 0xB8;

    constexpr uint8_t IK_Tilde  = 0xC0;
    constexpr uint8_t IK_PageUp = 0x21;
    constexpr ptrdiff_t Viewport_Actor = 0x30;   // the PlayerController
    constexpr uint8_t IST_Press = 1;

    // UObject vtable slot 4, the slot AddInteraction itself calls to raise its script event.
    constexpr size_t UObject_ProcessEvent = 4;

    // FString::operator= only copies out of the source, so a literal can stand in for one.
    struct FStringIn { const wchar_t* Data; int32_t ArrayNum; int32_t ArrayMax; };

    using AddInteraction_t = void*   (__thiscall*)(void* self, const FStringIn* name, void* attachTo);
    using FNameCtor_t      = int32_t*(__thiscall*)(int32_t* self, const wchar_t* name, int32_t findType);
    using FindFunction_t   = void*   (__thiscall*)(void* self, int32_t name, int32_t globalOnly);
    using ProcessEvent_t   = void    (__thiscall*)(void* self, void* function, void* parms, void* result);

    SafetyHookInline g_masterProcessKeyEvent{};
    AddInteraction_t g_addInteraction = nullptr;
    FNameCtor_t      g_fnameCtor = nullptr;
    FindFunction_t   g_findFunction = nullptr;

    void*& FieldAt(void* object, ptrdiff_t offset)
    {
        return *reinterpret_cast<void**>(static_cast<uint8_t*>(object) + offset);
    }

    // Raises a script function that takes no parameters. False if this object has no such function,
    // which is why the FName is looked up with FNAME_Find rather than added.
    bool CallNullary(void* object, const wchar_t* name)
    {
        int32_t fname = 0;
        g_fnameCtor(&fname, name, 0);

        if (fname == 0)
            return false;

        auto function = g_findFunction(object, fname, 0);

        if (!function)
            return false;

        auto vtable = *static_cast<ProcessEvent_t**>(object);
        vtable[UObject_ProcessEvent](object, function, nullptr, nullptr);
        return true;
    }

    // Runs a console command as typed (Actor.ConsoleCommand(string Command) returns string, a native function)
    void ConsoleCommand(void* actor, const wchar_t* command)
    {
        int32_t fname = 0;
        g_fnameCtor(&fname, L"ConsoleCommand", 0);
        auto function = fname ? g_findFunction(actor, fname, 0) : nullptr;
        if (!function)
        {
            spdlog::error("ConsoleRestore: no ConsoleCommand on the player");
            return;
        }
        const int32_t length = static_cast<int32_t>(std::wcslen(command)) + 1;
        struct { FStringIn command; FStringIn result; } parms{ { command, length, length }, { nullptr, 0, 0 } };
        auto vtable = *static_cast<ProcessEvent_t**>(actor);
        vtable[UObject_ProcessEvent](actor, function, &parms, nullptr);
        // Its output, as the console would print it ("Unrecognized command" when the game lacks the cheat)
        auto narrow = [](const wchar_t* w, int32_t n)
        {
            std::string out;
            for (int32_t i = 0; w && i < n && w[i]; ++i)
                out += static_cast<char>(w[i] < 128 ? w[i] : '?');
            return out;
        };
        spdlog::info("ConsoleRestore: {} -> \"{}\"", narrow(command, length), narrow(parms.result.Data, parms.result.ArrayNum));
    }

    // Page Up: ghost (fly through walls) and back to walking, for getting to places quickly while testing
    bool g_ghost = false;

    void CreateConsole(void* imaster, void* viewport)
    {
        static const wchar_t kConsoleClass[] = L"Engine.Console";
        constexpr int32_t kLength = static_cast<int32_t>(sizeof(kConsoleClass) / sizeof(wchar_t));

        const FStringIn name{ kConsoleClass, kLength, kLength };

        // No viewport puts it in GlobalInteractions, which see keys before the menus and draw on top.
        auto console = g_addInteraction(imaster, &name, nullptr);

        if (!console)
        {
            spdlog::error("ConsoleRestore: AddInteraction(\"Engine.Console\") returned none");
            return;
        }

        FieldAt(console, Interaction_ViewportOwner) = viewport;
        FieldAt(imaster, IMaster_Console) = console;

        // Also lets a profile's Tilde=Type and the console's other exec functions reach it.
        FieldAt(viewport, Viewport_Console) = console;

        // Fills the keyboard object the Typing state masks input with; nothing in the game calls it.
        if (!CallNullary(console, L"Setup"))
            spdlog::error("ConsoleRestore: console has no Setup(), typing may not take keys");

        spdlog::info("ConsoleRestore: console {:08X} on master {:08X}, viewport {:08X}",
            reinterpret_cast<uintptr_t>(console), reinterpret_cast<uintptr_t>(imaster),
            reinterpret_cast<uintptr_t>(viewport));
    }

    bool IsNetSession(void* engine)
    {
        auto flag = [engine](ptrdiff_t offset) { return *reinterpret_cast<int*>(static_cast<uint8_t*>(engine) + offset) != 0; };
        return engine && ((flag(Engine_bMultiplayer) && flag(Engine_bOnline)) || flag(Engine_bRecordReplay));
    }

    uint32_t& FlagsOf(void* interaction)
    {
        return *reinterpret_cast<uint32_t*>(static_cast<uint8_t*>(interaction) + Interaction_Flags);
    }

    int __fastcall MasterProcessKeyEvent_Hook(void* self, void*, int key, int action, float delta, void* viewport)
    {
        auto client = self ? FieldAt(self, IMaster_Client) : nullptr;
        auto console = self ? FieldAt(self, IMaster_Console) : nullptr;

        if (client && (IsNetSession(FieldAt(client, Client_Engine)) || EliteDifficulty_IsElite()))
        {
            if (!console)
                return g_masterProcessKeyEvent.unsafe_fastcall<int>(self, nullptr, key, action, delta, viewport);

            // Opened in the menus before the session started: Type() in the Typing state closes it
            if (FlagsOf(console) & Interaction_bVisible)
                CallNullary(console, L"Type");

            uint32_t active = FlagsOf(console) & Interaction_bActive;
            FlagsOf(console) &= ~Interaction_bActive;
            int result = g_masterProcessKeyEvent.unsafe_fastcall<int>(self, nullptr, key, action, delta, viewport);
            FlagsOf(console) |= active;
            return result;
        }

        if (static_cast<uint8_t>(key) == IK_PageUp && static_cast<uint8_t>(action) == IST_Press && viewport && !(console && (FlagsOf(console) & Interaction_bVisible)))
        {
            if (auto actor = FieldAt(viewport, Viewport_Actor))
            {
                g_ghost = !g_ghost;
                ConsoleCommand(actor, g_ghost ? L"ghost" : L"walk");
                return 1;
            }
        }

        if (static_cast<uint8_t>(key) == IK_Tilde && static_cast<uint8_t>(action) == IST_Press && self && viewport)
        {
            if (!console)
                CreateConsole(self, viewport);

            console = FieldAt(self, IMaster_Console);

            // Declining rather than eating the key: if Type() is not there the game should still get
            // whatever tilde is bound to.
            if (console && CallNullary(console, L"Type"))
                return 1;
        }

        return g_masterProcessKeyEvent.unsafe_fastcall<int>(self, nullptr, key, action, delta, viewport);
    }
}

FEATURE(PostInit, ConsoleRestore)
{
    if (!bEnableConsole)
        return;

    auto masterProcessKeyEvent = hook::pattern("51 8A 44 24 08 56 57 8B 7C 24 18 57");
    auto addInteraction        = hook::pattern("83 EC 14 8B 44 24 18 53 56 57 33 FF");
    auto fnameCtor             = hook::pattern("83 EC 44 A1 ? ? ? ? 55 8B 6C 24 4C 85 ED 56");
    auto findFunction          = hook::pattern("8B 41 0C 56 8B 74 24 08 8B D6 83 E2 7F");

    for (auto [what, pattern] : { std::pair{ "MasterProcessKeyEvent", &masterProcessKeyEvent },
                                  std::pair{ "AddInteraction", &addInteraction },
                                  std::pair{ "FName", &fnameCtor },
                                  std::pair{ "FindFunction", &findFunction } })
    {
        if (pattern->size() != 1)
        {
            spdlog::error("ConsoleRestore: {} not found, console not restored", what);
            return;
        }
    }

    g_addInteraction = reinterpret_cast<AddInteraction_t>(addInteraction.get_first(0));
    g_fnameCtor      = reinterpret_cast<FNameCtor_t>(fnameCtor.get_first(0));
    g_findFunction   = reinterpret_cast<FindFunction_t>(findFunction.get_first(0));

    g_masterProcessKeyEvent = safetyhook::create_inline(masterProcessKeyEvent.get_first(0), MasterProcessKeyEvent_Hook);

    spdlog::info("ConsoleRestore: hook at {:08X} {}", reinterpret_cast<uintptr_t>(masterProcessKeyEvent.get_first(0)),
        g_masterProcessKeyEvent ? "installed" : "FAILED");
}
