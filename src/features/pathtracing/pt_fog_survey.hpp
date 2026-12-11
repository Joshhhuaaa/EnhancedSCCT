#pragma once

#include <cstdint>

// Test setting Graphics.PathTracingFogSurvey: the level's blended draws by material and class, logged once per level
// (pt_fog_survey.cpp)
namespace pt::FogSurvey
{
    bool Enabled();
    void Install(const uintptr_t* renderInterfaceVtable);
    void OnDraw(const uint8_t* renderInterface, bool translucentPass, bool inView, uint32_t primitives, bool alphaBlend,
                uint32_t src, uint32_t dst);
    void LevelChanged();
    void Report();
}
