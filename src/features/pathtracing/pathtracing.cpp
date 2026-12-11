#include "stdafx.h"
#include "common.hpp"
#include "config.hpp"
#include "feature.hpp"
#include "pathtracing.hpp"
#include "pt_device.hpp"
#include "pt_scene.hpp"

// The game selects its graphics device at startup. A menu change selects the renderer for the next launch.

static Config::Value bPathTracing("Graphics", "PathTracing", false);

bool PathTracing_Setting()
{
    return bPathTracing != 0;
}

// Path tracing sets the game's own settings it needs and locks their menu rows (ForcedSettings, advanced_page.cpp).
// false: the player controls them in the game's menus while path tracing is on (for testing a setting's effect)
constexpr bool ForceGameSettingsEnabled = true;

bool PathTracing_ForcesGameSettings()
{
    return ForceGameSettingsEnabled;
}

bool PathTracing_Enabled()
{
    return pt::Device::Active() && pt::Backend::Ready();
}

bool PathTracing_Set(bool on)
{
    if (on && !pt::Device::Supported())
        return false;

    auto requested = bPathTracing;
    requested.value = on ? 1.0f : 0.0f;
    if (!Config::Write(requested))
        return false;
    bPathTracing.value = requested.value;
    spdlog::info("PathTracing: {}{}", on ? "on" : "off",
        on != pt::Device::Active() ? ", from the next start of the game" : "");
    return true;
}

bool EditorLaunchRequested();

namespace
{
    // The game's settings path tracing sets, in the game's ini before appInit loads it. The Advanced and Shader Options
    // pages lock their rows while path tracing is checked (advanced_page.cpp).
    //   needed: the SM3.0 HDR path the tracer reads (its shaders, its FP16 scene target), its tone mapping over the traced
    //           image, and what the raster layers take from the game's own draws: parallax (with the height maps the
    //           relief is made from), specular maps, trilinear mip filtering, the high resolution textures, and the
    //           high quality soft shadows: without them the game draws its lit passes another way, and the capture
    //           loses every normal-mapped and skinned draw (the frame comes out white)
    //   lowest: what only the game's own lighting uses, which the trace replaces: antialiasing, the shadow maps' size,
    //           hardware shadow mapping
    // Texture filtering and vertical sync stay the player's: the raster layers sample with the game's anisotropy.
    struct Forced
    {
        const wchar_t* section;
        const wchar_t* key;
        const wchar_t* value;
    };
    constexpr const wchar_t* Client = L"WinDrv.WindowsClient";
    constexpr const wchar_t* Driver = L"D3DDrv.D3DRenderDevice";
    constexpr Forced ForcedSettings[] = {
        { Client, L"ShaderModel", L"3" },
        { Client, L"HDR", L"1" },
        { Client, L"ToneMapping", L"1" },
        { Client, L"ParallaxMapping", L"1" },
        { Client, L"Specular", L"1" },
        { Client, L"Trilinear", L"1" },
        { Driver, L"UseTrilinear", L"True" },
        { Client, L"HiResTextures", L"1" },
        { Client, L"AntiAliasing", L"0" },
        { Client, L"ShadowQuality", L"0" },
        { Client, L"HQSoftShadows", L"1" },
        { Driver, L"UseHWShadowMapping", L"False" },
    };

    // Ini keys and values are ASCII
    std::string Narrow(std::wstring_view text)
    {
        std::string out;
        for (wchar_t c : text)
            out += c < 0x80 ? static_cast<char>(c) : '?';
        return out;
    }

    // The player's own values of what path tracing set, put back when it is turned off
    std::filesystem::path RestorePath()
    {
        return sAsiPath / "pt_restore.ini";
    }

    std::wstring ReadIni(const std::filesystem::path& file, const wchar_t* section, const wchar_t* key)
    {
        wchar_t value[64]{};
        GetPrivateProfileStringW(section, key, L"\x01", value, static_cast<DWORD>(std::size(value)), file.c_str());
        return value;
    }

    std::filesystem::path GameIni()
    {
        auto ini = GameIniPath();
        if (ini.empty() || !std::filesystem::exists(ini))
            return {};
        return ini;
    }

    void ForceGameSettings()
    {
        const auto ini = GameIni();
        if (ini.empty())
        {
            spdlog::warn("PathTracing: the game's ini was not found, its settings not set for path tracing");
            return;
        }
        const auto restore = RestorePath();
        for (const auto& f : ForcedSettings)
        {
            const std::wstring was = ReadIni(ini, f.section, f.key);
            if (was == f.value)
                continue;
            // The first value path tracing replaced is the player's
            if (was != L"\x01" && ReadIni(restore, f.section, f.key) == L"\x01")
                WritePrivateProfileStringW(f.section, f.key, was.c_str(), restore.c_str());
            if (WritePrivateProfileStringW(f.section, f.key, f.value, ini.c_str()))
                spdlog::info("PathTracing: {}={} in the game's ini (was {}), as path tracing needs", Narrow(f.key), Narrow(f.value),
                    was == L"\x01" ? std::string("unset") : Narrow(was));
            else
                spdlog::error("PathTracing: could not write {} to the game's ini (error {})", Narrow(f.key), GetLastError());
        }
    }

    void RestoreGameSettings()
    {
        const auto restore = RestorePath();
        if (!std::filesystem::exists(restore))
            return;
        const auto ini = GameIni();
        if (ini.empty())
            return;
        for (const auto& f : ForcedSettings)
        {
            const std::wstring own = ReadIni(restore, f.section, f.key);
            // Only what path tracing left: a value changed since (the game's own menus with path tracing off) stays
            if (own == L"\x01" || ReadIni(ini, f.section, f.key) != f.value)
                continue;
            if (WritePrivateProfileStringW(f.section, f.key, own.c_str(), ini.c_str()))
                spdlog::info("PathTracing: {}={} in the game's ini again, the player's own", Narrow(f.key), Narrow(own));
        }
        std::error_code error;
        std::filesystem::remove(restore, error);
    }
}

FEATURE(PreInit, PathTracing)
{
    // The editor's viewports keep the native D3D9 runtime
    if (EditorLaunchRequested())
    {
        spdlog::info("PathTracing: off under the editor");
        return;
    }

    if (bPathTracing != 0)
    {
        if (PathTracing_ForcesGameSettings())
            ForceGameSettings();
        else
            spdlog::info("PathTracing: the game's own settings are not forced, the player's stay");
    }
    else
        RestoreGameSettings();
    pt::Device::Install(bPathTracing != 0);
}
