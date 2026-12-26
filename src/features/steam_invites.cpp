#include "stdafx.h"
#include "common.hpp"
#include "feature.hpp"
#include "ip_join.hpp"
#include "upnp.hpp"

#include <winsock2.h>
#include <ws2tcpip.h>

#include <atomic>
#include <random>
#include <thread>

#include <steam/steam_api.h>
#include <steam/steam_api_flat.h>

// Steam friends can invite and join co-op games through the overlay. It only works when Steam knows the process as SCCT
// launched from the Steam library, or with a steam_appid.txt. Otherwise the feature stays off and LAN and
// IP Join are unchanged.

// While this copy hosts, its Rich Presence "connect" holds its internet address (asked of a public STUN server)
// and LAN address; Steam shows friends Join Game and sends it with invites, and the joiner connects as IP Join does.

constexpr bool bSteamInvites = true;

namespace
{
    constexpr const char* JoinArgument = "-escctjoin=";

    constexpr std::pair<const char*, const char*> StunServers[] = {
        { "stun.l.google.com", "19302" },
        { "stun.cloudflare.com", "3478" },
    };
    constexpr DWORD StunTimeoutMs = 1500;

    decltype(&SteamAPI_ISteamFriends_SetRichPresence)   g_setRichPresence = nullptr;
    decltype(&SteamAPI_ISteamFriends_ClearRichPresence) g_clearRichPresence = nullptr;
    decltype(&SteamAPI_ISteamFriends_GetFriendPersonaName) g_friendName = nullptr;
    decltype(&SteamAPI_ManualDispatch_RunFrame)         g_runFrame = nullptr;
    decltype(&SteamAPI_ManualDispatch_GetNextCallback)  g_nextCallback = nullptr;
    decltype(&SteamAPI_ManualDispatch_FreeLastCallback) g_freeCallback = nullptr;
    ISteamFriends* g_friends = nullptr;
    HSteamPipe     g_pipe = 0;

    SafetyHookInline g_menuTick{};

    // Bumped on every hosting change, so a slow address lookup for a session already over is dropped
    std::atomic<uint32_t> g_hosting{ 0 };

    template <typename Fn>
    Fn Import(HMODULE module, const char* name)
    {
        return reinterpret_cast<Fn>(GetProcAddress(module, name));
    }

    // The address this PC sends from to reach the internet; connecting a UDP socket sends nothing
    std::string LanAddress()
    {
        SOCKET s = socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP);
        if (s == INVALID_SOCKET)
            return {};

        sockaddr_in remote{};
        remote.sin_family = AF_INET;
        remote.sin_port = htons(53);
        inet_pton(AF_INET, "8.8.8.8", &remote.sin_addr);

        std::string text;
        sockaddr_in local{};
        int size = sizeof(local);
        char buffer[INET_ADDRSTRLEN] = {};
        if (connect(s, reinterpret_cast<sockaddr*>(&remote), sizeof(remote)) == 0 &&
            getsockname(s, reinterpret_cast<sockaddr*>(&local), &size) == 0 &&
            inet_ntop(AF_INET, &local.sin_addr, buffer, sizeof(buffer)))
            text = buffer;
        closesocket(s);
        return text;
    }

    // A STUN binding request (RFC 5389): the server answers with the address the request arrived from
    std::string InternetAddress()
    {
        SOCKET s = socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP);
        if (s == INVALID_SOCKET)
            return {};

        const DWORD timeout = StunTimeoutMs;
        setsockopt(s, SOL_SOCKET, SO_RCVTIMEO, reinterpret_cast<const char*>(&timeout), sizeof(timeout));

        std::string text;
        for (const auto& [host, port] : StunServers)
        {
            addrinfo hints{};
            hints.ai_family = AF_INET;
            hints.ai_socktype = SOCK_DGRAM;
            addrinfo* found = nullptr;
            if (getaddrinfo(host, port, &hints, &found) != 0)
                continue;

            std::random_device random;
            uint8_t request[20] = { 0x00, 0x01, 0x00, 0x00, 0x21, 0x12, 0xA4, 0x42 };
            for (size_t i = 8; i < sizeof(request); ++i)
                request[i] = static_cast<uint8_t>(random());
            sendto(s, reinterpret_cast<const char*>(request), sizeof(request), 0, found->ai_addr, static_cast<int>(found->ai_addrlen));
            freeaddrinfo(found);

            uint8_t reply[512];
            const int length = recv(s, reinterpret_cast<char*>(reply), sizeof(reply), 0);
            if (length < 20 || reply[0] != 0x01 || reply[1] != 0x01 || memcmp(reply + 4, request + 4, 16) != 0)
                continue;

            for (int at = 20; at + 4 <= length;)
            {
                const uint16_t type = reply[at] << 8 | reply[at + 1];
                const uint16_t size = reply[at + 2] << 8 | reply[at + 3];
                const uint8_t* value = reply + at + 4;
                if (at + 4 + size > length)
                    break;
                // XOR-MAPPED-ADDRESS, or the older MAPPED-ADDRESS; family 1 is IPv4
                if ((type == 0x0020 || type == 0x0001) && size >= 8 && value[1] == 0x01)
                {
                    uint8_t ip[4];
                    for (int i = 0; i < 4; ++i)
                        ip[i] = type == 0x0020 ? value[4 + i] ^ request[4 + i] : value[4 + i];
                    text = std::format("{}.{}.{}.{}", ip[0], ip[1], ip[2], ip[3]);
                    break;
                }
                at += 4 + ((size + 3) & ~3);
            }
            if (!text.empty())
                break;
        }
        closesocket(s);
        return text;
    }

    void SetConnect(const std::string& addresses)
    {
        const std::string connect = JoinArgument + addresses;
        g_setRichPresence(g_friends, "connect", connect.c_str());
        spdlog::info("SteamInvites: hosting, friends can join with \"{}\"", connect);
    }

    void Advertise(uint32_t session)
    {
        WSADATA wsa;
        WSAStartup(MAKEWORD(2, 2), &wsa);

        const std::string lan = LanAddress();
        const std::string internet = InternetAddress();

        std::string addresses = internet;
        if (!lan.empty() && lan != internet)
            addresses += (addresses.empty() ? "" : ",") + lan;

        if (g_hosting != session)
        {
            spdlog::info("SteamInvites: the session ended before the address lookup finished");
            return;
        }
        if (addresses.empty())
        {
            spdlog::warn("SteamInvites: no address found for this PC; friends cannot join through Steam");
            return;
        }
        if (internet.empty())
            spdlog::warn("SteamInvites: no STUN server answered, so only friends on this network can join through Steam");

        SetConnect(addresses);
    }

    void OnHosting(bool hosting)
    {
        const uint32_t session = ++g_hosting;
        if (hosting)
        {
            std::thread(Advertise, session).detach();
            return;
        }

        g_clearRichPresence(g_friends);
        spdlog::info("SteamInvites: no longer hosting, Join Game removed");
    }

    // A host on the same network as this PC shows the same internet address, which routers rarely loop back,
    // so its LAN address is used then
    void Join(std::string connect, std::string name)
    {
        WSADATA wsa;
        WSAStartup(MAKEWORD(2, 2), &wsa);

        const std::string addresses = connect.substr(connect.find('=') + 1);
        const size_t comma = addresses.find(',');
        std::string host = addresses.substr(0, comma);
        if (comma != std::string::npos)
        {
            const std::string ours = InternetAddress();
            if (ours == host)
                host = addresses.substr(comma + 1);
            spdlog::info("SteamInvites: host addresses {}, this PC's internet address {}", addresses, ours.empty() ? "unknown" : ours);
        }

        if (host.empty())
        {
            spdlog::warn("SteamInvites: no address in \"{}\"", connect);
            return;
        }
        IpJoin_Request(host, name);
    }

    void HandleCallbacks()
    {
        g_runFrame(g_pipe);
        CallbackMsg_t message{};
        while (g_nextCallback(g_pipe, &message))
        {
            if (message.m_iCallback == GameRichPresenceJoinRequested_t::k_iCallback)
            {
                const auto* request = reinterpret_cast<const GameRichPresenceJoinRequested_t*>(message.m_pubParam);
                const std::string connect(request->m_rgchConnect, strnlen(request->m_rgchConnect, sizeof(request->m_rgchConnect)));
                const std::string name = request->m_steamIDFriend.IsValid() ? g_friendName(g_friends, request->m_steamIDFriend.ConvertToUint64()) : "";
                spdlog::info("SteamInvites: Join Game from \"{}\": \"{}\"", name, connect);
                if (connect.starts_with(JoinArgument))
                    std::thread(Join, connect, name).detach();
            }
            g_freeCallback(g_pipe);
        }
    }

    void __fastcall MenuTick_Hook(void* self, void*, float seconds)
    {
        HandleCallbacks();
        IpJoin_Advance(self);
        g_menuTick.thiscall<void>(self, seconds);
    }
}

bool EditorLaunchRequested();

// Before the engine creates its D3D9 device, so the overlay can hook it; not PreInit, which runs under the loader lock
FEATURE(PostInit, SteamInvites)
{
    if (!bSteamInvites || EditorLaunchRequested() || std::wstring(GetCommandLineW()).find(L" -ucc") != std::wstring::npos)
        return;

    // Steam starts the game with the connect string on the command line when Join Game finds it not running
    const std::string commandLine = GetCommandLineA();
    if (const size_t at = commandLine.find(JoinArgument); at != std::string::npos)
    {
        const std::string connect = commandLine.substr(at, commandLine.find_first_of(" \"", at) - at);
        spdlog::info("SteamInvites: launched to join: \"{}\"", connect);
        std::thread(Join, connect, std::string()).detach();
    }

    auto menuTick = hook::pattern("56 8B 71 40 85 F6 74 2A D9 44 24 08 D8 0D");
    if (menuTick.size() != 1)
    {
        spdlog::error("SteamInvites: pattern not found, Steam invites off");
        return;
    }

    // steam_api only looks for an app ID after connecting to the Steam client, so without one that is skipped
    char appId[32] = {};
    char gameId[32] = {};
    GetEnvironmentVariableA("SteamAppId", appId, sizeof(appId));
    GetEnvironmentVariableA("SteamGameId", gameId, sizeof(gameId));
    std::error_code ec;
    const bool appIdFile = std::filesystem::exists("steam_appid.txt", ec) || std::filesystem::exists(sExePath / "steam_appid.txt", ec);
    spdlog::info("SteamInvites: SteamAppId \"{}\", SteamGameId \"{}\", steam_appid.txt {}", appId, gameId, appIdFile ? "found" : "not found");
    if (!appId[0] && !gameId[0] && !appIdFile)
    {
        spdlog::info("SteamInvites: not launched from Steam, Steam invites off");
        return;
    }

    spdlog::info("SteamInvites: loading steam_api.dll");
    const auto dllPath = sAsiPath / "steam_api.dll";
    HMODULE steam = LoadLibraryW(dllPath.c_str());
    if (!steam)
    {
        spdlog::info("SteamInvites: no steam_api.dll beside the .asi, Steam invites off");
        return;
    }

    auto initFlat       = Import<decltype(&SteamAPI_InitFlat)>(steam, "SteamAPI_InitFlat");
    auto steamUtils     = Import<decltype(&SteamAPI_SteamUtils_v011)>(steam, "SteamAPI_SteamUtils_v011");
    auto getAppId       = Import<decltype(&SteamAPI_ISteamUtils_GetAppID)>(steam, "SteamAPI_ISteamUtils_GetAppID");
    auto steamFriends   = Import<decltype(&SteamAPI_SteamFriends_v018)>(steam, "SteamAPI_SteamFriends_v018");
    auto getPersonaName = Import<decltype(&SteamAPI_ISteamFriends_GetPersonaName)>(steam, "SteamAPI_ISteamFriends_GetPersonaName");
    auto dispatchInit   = Import<decltype(&SteamAPI_ManualDispatch_Init)>(steam, "SteamAPI_ManualDispatch_Init");
    auto getPipe        = Import<decltype(&SteamAPI_GetHSteamPipe)>(steam, "SteamAPI_GetHSteamPipe");
    g_setRichPresence   = Import<decltype(&SteamAPI_ISteamFriends_SetRichPresence)>(steam, "SteamAPI_ISteamFriends_SetRichPresence");
    g_clearRichPresence = Import<decltype(&SteamAPI_ISteamFriends_ClearRichPresence)>(steam, "SteamAPI_ISteamFriends_ClearRichPresence");
    g_friendName        = Import<decltype(&SteamAPI_ISteamFriends_GetFriendPersonaName)>(steam, "SteamAPI_ISteamFriends_GetFriendPersonaName");
    g_runFrame          = Import<decltype(&SteamAPI_ManualDispatch_RunFrame)>(steam, "SteamAPI_ManualDispatch_RunFrame");
    g_nextCallback      = Import<decltype(&SteamAPI_ManualDispatch_GetNextCallback)>(steam, "SteamAPI_ManualDispatch_GetNextCallback");
    g_freeCallback      = Import<decltype(&SteamAPI_ManualDispatch_FreeLastCallback)>(steam, "SteamAPI_ManualDispatch_FreeLastCallback");
    if (!initFlat || !steamUtils || !getAppId || !steamFriends || !getPersonaName || !dispatchInit || !getPipe ||
        !g_setRichPresence || !g_clearRichPresence || !g_friendName || !g_runFrame || !g_nextCallback || !g_freeCallback)
    {
        spdlog::error("SteamInvites: steam_api.dll is not the version this build expects, Steam invites off");
        FreeLibrary(steam);
        return;
    }

    spdlog::info("SteamInvites: connecting to Steam");
    SteamErrMsg error{};
    const ESteamAPIInitResult result = initFlat(&error);
    if (result != k_ESteamAPIInitResult_OK)
    {
        spdlog::info("SteamInvites: Steam not available ({}: {}), Steam invites off", static_cast<int>(result), error);
        FreeLibrary(steam);
        return;
    }

    // Callbacks are fetched by hand each frame, as the flat API has no callback objects
    spdlog::info("SteamInvites: connected, starting the callbacks");
    dispatchInit();
    spdlog::info("SteamInvites: getting the pipe");
    g_pipe = getPipe();
    spdlog::info("SteamInvites: getting the friends interface");
    g_friends = steamFriends();

    spdlog::info("SteamInvites: hooking the menu tick");
    g_menuTick = safetyhook::create_inline(menuTick.get_first(0), MenuTick_Hook);
    if (!g_menuTick)
    {
        spdlog::error("SteamInvites: menu tick hook failed, Steam invites off");
        return;
    }

    UPnP_AddHostingListener(OnHosting);
    spdlog::info("SteamInvites: reading the app ID and name");
    spdlog::info("SteamInvites: Steam initialized as app {} for {}", getAppId(steamUtils()), getPersonaName(g_friends));
}
