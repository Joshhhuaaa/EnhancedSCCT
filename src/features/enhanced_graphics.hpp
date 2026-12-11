#pragma once

#include <cstdint>

// The Enhanced tab's Graphics page (P_EnhancedGraphics in options_PC.mgm). enhanced_settings.cpp builds its handler
// from the same settings class as the General page's and runs it beside that one; this file is the page itself.

// Puts the page's functions into a copy of the settings class's vtable. False if the page's game functions were not
// found, and then the page gets no handler.
bool EnhancedGraphics_FillVTable(uintptr_t* vtable);

// The page's id, the CRC-32 of its name
uint32_t EnhancedGraphics_PageId();

// Each tick the page is on top (button_prompts.cpp): shows the download's progress and opens the page's pending
// message box
void EnhancedGraphics_Shown(uint8_t* page);
