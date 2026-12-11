#pragma once

#include <cstdint>

// The Enhanced tab's HDR page (P_EnhancedHdr in options_PC.mgm), reached from the Graphics page. enhanced_settings.cpp
// builds its handler from the same settings class as the General page's and runs it beside that one; this file is the
// page itself.

// Puts the page's functions into a copy of the settings class's vtable. False if the page's game functions were not
// found, and then the page gets no handler.
bool EnhancedHdr_FillVTable(uintptr_t* vtable);

// The page's id, the CRC-32 of its name
uint32_t EnhancedHdr_PageId();

// Each tick the page is on top (button_prompts.cpp): the HDR output shows the page's values and the calibration box, and
// the page tells why HDR does not show
void EnhancedHdr_Shown(uint8_t* page);
