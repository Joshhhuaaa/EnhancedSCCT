#pragma once

#include <cstdint>

// The upscaler and denoiser runtimes path tracing needs beside EnhancedSCCT.asi: AMD FidelityFX on AMD and other GPUs,
// NVIDIA Streamline and DLSS on NVIDIA GPUs. We may not ship them, so the options' Graphics page downloads them on
// request from AMD's and NVIDIA's own GitHub releases, checks each against the hash of the SDK version the
// reconstructor is built for, and restarts the game.

enum class PtFilesState
{
    Missing,       // the GPU's set is not all there, nothing downloading
    Present,       // all there (by name and size)
    Downloading,
    Failed,
    Done,          // downloaded this session; a restart loads them
};

struct PtFilesStatus
{
    PtFilesState state;
    int          percent;   // while downloading
};

PtFilesStatus PtFiles_Status();

// The GPU's vendor as shown to the player (L"AMD" or L"NVIDIA"), and the download's size in MB
const wchar_t* PtFiles_Vendor();
uint32_t       PtFiles_DownloadMB();

// Starts the download in the background; no-op while one runs
void PtFiles_StartDownload();

// Starts a second copy of the game, which waits for this one to end, and closes this one
void PtFiles_Restart();
