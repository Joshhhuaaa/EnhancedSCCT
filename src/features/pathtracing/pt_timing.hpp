#pragma once

#include <cstdint>

// CPU time of the tracer's work on the render thread (PathTracingTiming = 1), logged with the GPU passes'
// (pt_backend_timing.cpp); PathTracingTiming = 2 shows them on screen as well (pt_material_overrides.cpp DrawOverlay)
namespace pt::Timing
{
    enum Cpu : uint32_t
    {
        Cpu_Raster,        // the raster layers' redraws of the game's draws
        Cpu_Capture,       // capturing the game's draws for the scene, the dynamic ones' uploads included
        Cpu_Dynamic,       // gathering a dynamic draw's geometry, the two below included
        Cpu_Unwrap,        // asking D3D9On12 for a game buffer's D3D12 resource
        Cpu_Copy,          // copying a game buffer it will not hand over through Lock
        Cpu_Cookies,       // the projected spot lights' textures
        Cpu_Render,        // recording and submitting the traced frame, all of the below included
        Cpu_SlotWait,      // waiting for the frame slot's previous use to finish
        Cpu_Scene,         // the scene's geometry, acceleration structures and lights
        Cpu_VirtualGeometry,   // ...of it, virtual geometry's: its level of detail, jobs and sections (pt_vg.hpp)
        Cpu_Reconstruct,   // the reconstruction helper's handoff
        Cpu_GlassOverSky,  // traced glass and fog laid over the sky zone (a pass of its own, not a frame)
        Cpu_Count
    };

    bool On();
    bool OverlayOn();

    // The traced frame was submitted: the Cpu_Render span ending next counts as a frame. A frame is one the game
    // rendered and the tracer traced, once (a render that gave up before tracing is not one)
    void FrameTraced();

    // The reconstruction helper's steps' GPU time (pt_reconstruct_ipc.hpp ReconstructStep), for a frame it has finished
    void AddReconstruct(const float stepMs[4]);

    // What the overlay shows, averaged over the last half second: one line per pass or step, depth 1 for a part of the
    // line above it; share: of the GPU total (gpu lines) or of the frame (CPU lines)
    struct OverlayLine
    {
        const char* name;
        float       ms;
        float       share;
        uint32_t    depth;
        bool        gpu;
    };
    struct OverlayData
    {
        float       frameMs = 0.0f;     // a traced frame, wall clock
        float       gpuMs = 0.0f;       // the GPU total
        OverlayLine lines[32]{};
        uint32_t    count = 0;
        // Lines of text under them: the half second's worst frame and what took it, virtual geometry's triangles
        char        notes[3][96]{};
        uint32_t    noteCount = 0;
    };
    // False before the first half second has been measured
    bool Overlay(OverlayData& out);

    // Virtual geometry's triangles as built (millions), by what the view makes of their sections (VgUpdate): seen of
    // late (seenOutM of it in patches out of the view's cone), in the view's cone but not seen (behind walls), out of
    // the cone; and the pixels a triangle it is at
    void SetVirtualGeometry(float seenM, float seenOutM, float hiddenM, float outM, float pixels);

    // Adds the time from construction to destruction to `which`
    class Span
    {
    public:
        explicit Span(Cpu which);
        ~Span();
        Span(const Span&) = delete;
        Span& operator=(const Span&) = delete;

    private:
        Cpu     which;
        int64_t start = 0;
    };
}
