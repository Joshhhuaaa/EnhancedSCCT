#include "stdafx.h"
#include "common.hpp"
#include "pt_level_settings.hpp"

#include <algorithm>
#include <cmath>
#include <filesystem>

namespace
{
    std::string map;
    uint32_t generation = 1;
    // The file as last seen: a change to it counts as a new generation
    std::filesystem::file_time_type seenTime{};
    uint32_t framesSinceCheck = 0;

    float skyLight = 1.0f;
    uint32_t skyGeneration = 0;
    float emissiveScale = 1.0f;
    uint32_t emissiveGeneration = 0;

    std::filesystem::path File()
    {
        return sAsiPath / "EnhancedSCCT_PathTracing.ini";
    }

    std::filesystem::file_time_type WriteTime()
    {
        std::error_code ec;
        const auto t = std::filesystem::last_write_time(File(), ec);
        return ec ? std::filesystem::file_time_type{} : t;
    }
}

void pt::LevelSettings::SetMap(std::string name)
{
    map = std::move(name);
    seenTime = WriteTime();
    ++generation;
    spdlog::info("PtLevelSettings: map {}, {} {}", map.empty() ? "?" : map, File().string(), Exists() ? "read" : "not found");
}

const std::string& pt::LevelSettings::Map()
{
    return map;
}

void pt::LevelSettings::Poll()
{
    if (++framesSinceCheck < 30)
        return;
    framesSinceCheck = 0;
    if (const auto t = WriteTime(); t != seenTime)
    {
        seenTime = t;
        ++generation;
        spdlog::info("PtLevelSettings: {} changed, read again", File().string());
    }
}

uint32_t pt::LevelSettings::Generation()
{
    return generation;
}

bool pt::LevelSettings::Exists()
{
    std::error_code ec;
    return std::filesystem::exists(File(), ec);
}

std::optional<std::string> pt::LevelSettings::Key(const char* key)
{
    const std::string file = File().string();
    char text[2048];
    for (const char* section : { map.c_str(), "Default" })
    {
        if (!*section)
            continue;
        constexpr const char* Missing = "\x01";
        GetPrivateProfileStringA(section, key, Missing, text, DWORD(std::size(text)), file.c_str());
        if (std::strcmp(text, Missing) != 0)
            return std::string(text);
    }
    return std::nullopt;
}

std::optional<float> pt::LevelSettings::Float(const char* key)
{
    const auto text = Key(key);
    if (!text)
        return std::nullopt;
    char* end = nullptr;
    const float value = std::strtof(text->c_str(), &end);
    if (end == text->c_str() || !std::isfinite(value))
    {
        spdlog::warn("PtLevelSettings: [{}] {} = {} is not a number", map, key, *text);
        return std::nullopt;
    }
    return value;
}

float pt::LevelSettings::EmissiveScale()
{
    if (emissiveGeneration != generation)
    {
        emissiveGeneration = generation;
        const auto v = Float("EmissiveScale");
        emissiveScale = v ? std::max(*v, 0.0f) : 10.0f;
        spdlog::info("PtLevelSettings: map {}: glowing surfaces' light x{}", map.empty() ? "?" : map, emissiveScale);
    }
    return emissiveScale;
}

float pt::LevelSettings::SkyLight()
{
    if (skyGeneration != generation)
    {
        skyGeneration = generation;
        const auto v = Float("SkyLight");
        skyLight = v ? std::clamp(*v, 0.0f, 1.0f) : 1.0f;
        spdlog::info("PtLevelSettings: map {}: sky light x{}", map.empty() ? "?" : map, skyLight);
    }
    return skyLight;
}
