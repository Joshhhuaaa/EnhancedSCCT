#include "stdafx.h"
#include "common.hpp"
#include "feature.hpp"
#include "version.h"

// Runs before appInit loads SplinterCell3.ini, so the game starts on the desktop resolution. The game's ini is the
// one in its common AppData folder, not System\. A missing ini is left for appInit to create from Default.ini;
// this then runs on the next boot instead.

constexpr bool bFirstBootResolution = true;

FEATURE(PreInit, FirstBootResolution)
{
    if (!bFirstBootResolution)
        return;

    const auto marker = sAsiPath / (APP_NAME "_first_boot.bin");
    if (std::filesystem::exists(marker))
        return;

    const auto ini = GameIniPath();
    if (ini.empty())
    {
        spdlog::error("FirstBootResolution: the game's data folder was not found, not installed");
        return;
    }
    if (!std::filesystem::exists(ini))
        return;

    DEVMODEW desktop{};
    desktop.dmSize = sizeof(desktop);
    if (!EnumDisplaySettingsW(nullptr, ENUM_CURRENT_SETTINGS, &desktop) || desktop.dmPelsWidth < 640 || desktop.dmPelsHeight < 480)
        return;

    // DisplayMode copies the fullscreen pair into the windowed pair for windowed and borderless
    const auto width  = std::to_wstring(desktop.dmPelsWidth);
    const auto height = std::to_wstring(desktop.dmPelsHeight);
    if (!WritePrivateProfileStringW(L"WinDrv.WindowsClient", L"FullscreenViewportX", width.c_str(), ini.c_str()) ||
        !WritePrivateProfileStringW(L"WinDrv.WindowsClient", L"FullscreenViewportY", height.c_str(), ini.c_str()))
    {
        spdlog::error("FirstBootResolution: SplinterCell3.ini not writable (error {})", GetLastError());
        return;
    }

    if (!std::ofstream(marker, std::ios::binary))
        spdlog::error("FirstBootResolution: could not create {}", marker);

    spdlog::info("FirstBootResolution: resolution set to the desktop's {}x{}", desktop.dmPelsWidth, desktop.dmPelsHeight);
}
