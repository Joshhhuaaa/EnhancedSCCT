#pragma once

struct IDirect3DDevice9;
struct IDirect3DSurface9;

// HDR10 output under path tracing (pt_hdr_output.cpp): the game's frame, its highlights carried past paper white from
// the traced scene, shown through a swap chain of our own in a child window over the game's, in BT.2020 and PQ.
namespace pt::Hdr
{
    // pt_device.cpp, once the game's device runs on D3D12: hooks its Present
    void Install(IDirect3DDevice9* device);

    // pt_capture.cpp, at the end of the main view: the scene colour target as the tracer composited it. `traced`: the
    // view was traced in normal vision, its highlights may be added
    void SceneDone(IDirect3DDevice9* device, IDirect3DSurface9* sceneColor, bool traced);
}
