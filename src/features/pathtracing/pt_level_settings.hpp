#pragma once

#include <cstdint>
#include <optional>
#include <string>

// The path tracer's values per level: plugins\EnhancedSCCT_PathTracing.ini, a section per map (its package name,
// e.g. [01_Lighthouse]) over [Default]. The file is read again when it changes, so a level can be tuned while it runs.
namespace pt::LevelSettings
{
    // At a level change: its map
    void SetMap(std::string map);
    const std::string& Map();
    // Once a frame: notices a change to the file (every 30 frames)
    void Poll();
    // Goes up at each map change and each change to the file: a reader reads its keys again when it differs
    uint32_t Generation();
    bool Exists();
    // A key's text: the map's section, then [Default]
    std::optional<std::string> Key(const char* key);
    std::optional<float> Float(const char* key);
    // How much of the sky's light a diffuse bounce gathers (SkyLight), 0..1
    float SkyLight();
    // The emissive lighting (Graphics.PathTracingEmissiveLighting): the light of the glowing surfaces, times
    // (EmissiveScale, 10 when not given)
    float EmissiveScale();
}
