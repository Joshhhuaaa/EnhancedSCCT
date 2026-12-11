#pragma once

struct ID3D12Device5;
struct ID3D12CommandQueue;
struct IDirect3DDevice9;

namespace pt::Device
{
    // Installs the Direct3DCreate9 hook. With `useDx12` the game's D3D9 device is created through D3D9On12 on our
    // D3D12 device, if the GPU supports DXR 1.1; otherwise the game gets the native D3D9 runtime.
    void Install(bool useDx12);

    // True when the game's device runs on our D3D12 device
    bool Active();
    bool Supported();

    // PCI vendor of the GPU the tracer runs on (0x10DE NVIDIA, 0x1002 AMD), 0 if none was found
    uint32_t VendorId();

    // While set, each of the game's D3D draws asks it first: true skips the draw. pt_capture.cpp sets it around the
    // engine's draw calls, where the engine applies its state, so the filter sees the state the draw would use.
    using DrawFilter_t = bool (*)(IDirect3DDevice9* device);
    void SetDrawFilter(DrawFilter_t filter);

    ID3D12Device5*      D3D12();
    ID3D12CommandQueue* Queue();

    // Whether our D3D12 device was removed; the first time, why, in the log: the removed reason and, with DRED on
    // (PathTracingDred), the operation each unfinished command list stopped at on the GPU and the allocations at a page
    // fault's address. `where` names who noticed. False without our device (native D3D9) or while it is fine.
    bool ReportRemoval(const char* where);

    // The graphics device is lost for good (removed by the GPU, or not recreated): the report above, a message, and the
    // game closes; the game would crash on it. Once; a second caller waits for the process to end.
    [[noreturn]] void CloseLostDevice(const char* where);
}
