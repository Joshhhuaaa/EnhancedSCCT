#pragma once

// The Shader Options page (P_ShaderAdvanced) while it is on top: with path tracing on, its HDR, tone mapping, parallax
// and soft shadow rows are locked, as path tracing sets them at the start of the game (pathtracing.cpp).
void AdvancedPage_ShaderOptionsShown(uint8_t* page);
