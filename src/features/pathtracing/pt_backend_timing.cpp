#include "stdafx.h"
#include "config.hpp"
#include "pt_backend_internal.hpp"
#include "pt_device.hpp"
#include "pt_timing.hpp"

// Time of the tracer's work (PathTracingTiming = 1): on the GPU a timestamp after each pass, read back when the frame's
// slot comes round again, and the reconstruction helper's steps (which it times the same way); on the CPU the spans of
// pt_timing.hpp. Averaged per frame and logged every few seconds; with PathTracingTiming = 2 also averaged over half a
// second for the overlay (pt_material_overrides.cpp DrawOverlay). Off, it records nothing and creates nothing.

namespace
{
    using namespace pt::bk;

    Config::Value bPtTiming("Graphics", "PathTracingTiming", 0);

    constexpr uint32_t LogFrames = 300;
    constexpr double   LogSeconds = 5.0;

    struct Interval
    {
        Stamp from, to;
        const char* name;
        uint32_t depth = 0;   // 1: a part of the line above
    };
    constexpr Interval Intervals[] = {
        { Stamp_Begin, Stamp_Scene, "scene" },
        { Stamp_VgBegin, Stamp_VgDiced, "vg dice", 1 },    // virtual geometry (pt_vg.hpp): its patches diced,
        { Stamp_VgDiced, Stamp_VgBuilt, "vg build", 1 },   // and its sections' acceleration structures
        { Stamp_Scene, Stamp_Emitters, "emitters" },
        { Stamp_Emitters, Stamp_Water, "water" },
        { Stamp_Water, Stamp_Primary, "primary" },
        { Stamp_Primary, Stamp_Direct, "direct" },
        { Stamp_Direct, Stamp_Caustics, "caustics" },
        { Stamp_Caustics, Stamp_IndirectDiffuse, "indirect diffuse" },
        { Stamp_IndirectDiffuse, Stamp_IndirectSpecular, "indirect specular" },
        { Stamp_IndirectSpecular, Stamp_Fog, "fog" },
        { Stamp_Fog, Stamp_CompositeBegin, "reconstruct" },
        { Stamp_CompositeBegin, Stamp_CompositeEnd, "composite" },
        { Stamp_Begin, Stamp_CompositeEnd, "total" },
    };
    constexpr size_t IntervalCount = std::size(Intervals);
    constexpr size_t ReconstructInterval = 11;  // the helper's steps are its parts
    constexpr size_t TotalInterval = IntervalCount - 1;
    static_assert(Intervals[ReconstructInterval].from == Stamp_Fog && Intervals[TotalInterval].from == Stamp_Begin);
    constexpr const char* StepNames[4] = { "denoise", "compose", "upscale", "finalize" };

    ID3D12QueryHeap* queries = nullptr;
    Buffer readback;
    double ticksToMs = 0.0;
    bool unavailable = false;
    uint32_t written[FramesInFlight] = {};   // bit per stamp recorded in that slot's frame
    bool resolved[FramesInFlight] = {};
    double sums[IntervalCount] = {};
    uint32_t frames = 0;
    LARGE_INTEGER logStart{};

    // The GPU's time from a traced frame's end to the next one's start: the game's own drawing on the queue the tracer
    // shares with D3D9On12, or the GPU waiting for the CPU
    uint64_t lastEnd = 0;       // ticks: the last frame collected's Stamp_CompositeEnd, 0 none
    double   outsideSum = 0.0;
    uint32_t outsideFrames = 0;

    constexpr const char* CpuNames[pt::Timing::Cpu_Count] = { "raster", "capture", "dynamic", "unwrap", "copy", "cookies", "render", "slot wait", "scene", "vg", "reconstruct", "glass over sky" };
    int64_t cpuTicks[pt::Timing::Cpu_Count] = {};
    uint32_t cpuFrames = 0;   // traced frames rendered since the last log
    double stepSums[4] = {};
    uint32_t stepFrames = 0;
    // Depth in the overlay: a span that is part of the one above it
    constexpr uint32_t CpuDepth[pt::Timing::Cpu_Count] = { 0, 0, 1, 2, 2, 0, 0, 1, 1, 2, 1, 0 };
    // Set by FrameTraced: the render span ending next counts a frame
    bool frameTraced = false;

    // The overlay's half second: sums, then what it shows
    constexpr double ShowSeconds = 0.5;
    struct Window
    {
        double   gpu[IntervalCount] = {};
        uint32_t gpuFrames = 0;
        double   steps[4] = {};
        uint32_t stepFrames = 0;
        int64_t  cpu[pt::Timing::Cpu_Count] = {};
        uint32_t frames = 0;   // traced frames rendered
        int64_t  start = 0;
        double   outside = 0.0;            // the GPU between traced frames (lastEnd)
        uint32_t outsideFrames = 0;
        double   gpuWorst = 0.0;           // the longest GPU total
        int64_t  worst = 0;                // the longest traced frame, wall clock (ticks), and its spans
        int64_t  worstCpu[pt::Timing::Cpu_Count] = {};
    };
    Window window;
    // The spans of the frame under way (since the last traced frame's render ended), for the window's worst
    int64_t frameCpu[pt::Timing::Cpu_Count] = {};
    int64_t lastRenderEnd = 0;
    // Virtual geometry's triangles (SetVirtualGeometry), the last frame's
    float vgSeen = 0.0f, vgSeenOut = 0.0f, vgHidden = 0.0f, vgOut = 0.0f, vgPixels = 0.0f;
    bool  vgSet = false;
    pt::Timing::OverlayData shown;
    bool shownValid = false;

    double QpcMs(int64_t ticks)
    {
        static const double perTick = []
        {
            LARGE_INTEGER freq{};
            QueryPerformanceFrequency(&freq);
            return 1000.0 / static_cast<double>(freq.QuadPart);
        }();
        return static_cast<double>(ticks) * perTick;
    }

    bool Ready()
    {
        if (queries)
            return true;
        if (unavailable || bPtTiming == 0)
            return false;
        uint64_t frequency = 0;
        ID3D12CommandQueue* queue = pt::Device::Queue();
        D3D12_QUERY_HEAP_DESC desc{};
        desc.Type = D3D12_QUERY_HEAP_TYPE_TIMESTAMP;
        desc.Count = Stamp_Count * FramesInFlight;
        if (!queue || FAILED(queue->GetTimestampFrequency(&frequency)) || frequency == 0 ||
            FAILED(Dev()->CreateQueryHeap(&desc, __uuidof(ID3D12QueryHeap), reinterpret_cast<void**>(&queries))) ||
            !CreateBuffer(readback, sizeof(uint64_t) * desc.Count, D3D12_HEAP_TYPE_READBACK, D3D12_RESOURCE_FLAG_NONE,
                "timestamp readback"))
        {
            spdlog::warn("PathTracing: GPU timestamps are not available, timing is off");
            Drop(queries);
            unavailable = true;
            return false;
        }
        ticksToMs = 1000.0 / static_cast<double>(frequency);
        QueryPerformanceCounter(&logStart);
        return true;
    }

    void Log()
    {
        LARGE_INTEGER now{};
        QueryPerformanceCounter(&now);
        const double ms = QpcMs(now.QuadPart - logStart.QuadPart);
        logStart = now;

        const uint32_t traced = std::max(cpuFrames, 1u);
        std::string line = fmt::format("PathTracing: {:.2f} ms a frame ({:.1f} fps); GPU ms", ms / traced, 1000.0 * traced / std::max(ms, 1.0));
        for (size_t i = 0; i < IntervalCount; ++i)
        {
            line += fmt::format(" {} {:.2f}", Intervals[i].name, sums[i] / frames);
            sums[i] = 0.0;
        }
        if (outsideFrames > 0)
            line += fmt::format(" outside the tracer (the game, idle) {:.2f}", outsideSum / outsideFrames);
        outsideSum = 0.0;
        outsideFrames = 0;
        if (stepFrames > 0)
        {
            line += "; reconstructor GPU ms";
            for (size_t i = 0; i < std::size(StepNames); ++i)
            {
                line += fmt::format(" {} {:.2f}", StepNames[i], stepSums[i] / stepFrames);
                stepSums[i] = 0.0;
            }
            stepFrames = 0;
        }
        line += "; CPU ms";
        for (uint32_t i = 0; i < pt::Timing::Cpu_Count; ++i)
        {
            line += fmt::format(" {} {:.2f}", CpuNames[i], QpcMs(cpuTicks[i]) / traced);
            cpuTicks[i] = 0;
        }
        if (vgSet)
            line += fmt::format("; vg {:.2f} M triangles at {:.0f} pixels: seen {:.2f} ({:.2f} of it out of the view's cone), "
                "hidden {:.2f}, out of view {:.2f}", vgSeen + vgHidden + vgOut, vgPixels, vgSeen, vgSeenOut, vgHidden, vgOut);
        spdlog::info(line);
        frames = 0;
        cpuFrames = 0;
    }
}

void pt::bk::TimeStamp(List* list, Stamp stamp)
{
    if (!Ready())
        return;
    list->EndQuery(queries, D3D12_QUERY_TYPE_TIMESTAMP, Slot() * Stamp_Count + stamp);
    written[Slot()] |= 1u << stamp;
}

void pt::bk::TimingResolve(List* list)
{
    const uint32_t slot = Slot();
    if (!queries || written[slot] == 0)
        return;
    // One stamp at a time: resolving one this frame did not write is undefined
    for (uint32_t s = 0; s < Stamp_Count; ++s)
    {
        const uint32_t index = slot * Stamp_Count + s;
        if (written[slot] & (1u << s))
            list->ResolveQueryData(queries, D3D12_QUERY_TYPE_TIMESTAMP, index, 1, readback.resource, index * sizeof(uint64_t));
    }
    resolved[slot] = true;
}

void pt::bk::TimingCollect()
{
    const uint32_t slot = Slot();
    const uint32_t stamps = written[slot];
    const bool complete = resolved[slot];
    written[slot] = 0;
    resolved[slot] = false;
    if (!queries || !complete)
    {
        lastEnd = 0;   // a frame not traced between: no gap to measure
        return;
    }

    uint64_t ticks[Stamp_Count]{};
    void* mapped = nullptr;
    const D3D12_RANGE range{ slot * Stamp_Count * sizeof(uint64_t), (slot + 1) * Stamp_Count * sizeof(uint64_t) };
    if (FAILED(readback.resource->Map(0, &range, &mapped)) || !mapped)
        return;
    std::memcpy(ticks, static_cast<const uint8_t*>(mapped) + range.Begin, sizeof(ticks));
    const D3D12_RANGE none{ 0, 0 };
    readback.resource->Unmap(0, &none);

    const uint32_t all = (1u << Stamp_Count) - 1u;
    if (stamps != all)
    {
        lastEnd = 0;
        return;
    }
    for (size_t i = 0; i < IntervalCount; ++i)
    {
        const uint64_t from = ticks[Intervals[i].from], to = ticks[Intervals[i].to];
        const double ms = to > from ? static_cast<double>(to - from) * ticksToMs : 0.0;
        sums[i] += ms;
        window.gpu[i] += ms;
        if (i == TotalInterval)
            window.gpuWorst = std::max(window.gpuWorst, ms);
    }
    ++window.gpuFrames;
    if (lastEnd != 0 && ticks[Stamp_Begin] > lastEnd)
    {
        const double ms = static_cast<double>(ticks[Stamp_Begin] - lastEnd) * ticksToMs;
        outsideSum += ms;
        ++outsideFrames;
        window.outside += ms;
        ++window.outsideFrames;
    }
    lastEnd = ticks[Stamp_CompositeEnd];
    // Every LogFrames frames, or every LogSeconds when frames are slow
    LARGE_INTEGER now{};
    QueryPerformanceCounter(&now);
    if (++frames >= LogFrames || QpcMs(now.QuadPart - logStart.QuadPart) >= LogSeconds * 1000.0)
        Log();
}

void pt::bk::TimingShutdown()
{
    Drop(queries);
    Release(readback);
    std::fill(std::begin(written), std::end(written), 0u);
    std::fill(std::begin(resolved), std::end(resolved), false);
    frames = 0;
    std::fill(std::begin(sums), std::end(sums), 0.0);
    cpuFrames = 0;
    std::fill(std::begin(cpuTicks), std::end(cpuTicks), 0);
    std::fill(std::begin(stepSums), std::end(stepSums), 0.0);
    stepFrames = 0;
    window = Window{};
    shownValid = false;
    lastEnd = 0;
    outsideSum = 0.0;
    outsideFrames = 0;
    std::fill(std::begin(frameCpu), std::end(frameCpu), 0);
    lastRenderEnd = 0;
    vgSet = false;
}

bool pt::Timing::On()
{
    return bPtTiming != 0;
}

bool pt::Timing::OverlayOn()
{
    return bPtTiming == 2;
}

void pt::Timing::FrameTraced()
{
    frameTraced = true;
}

void pt::Timing::AddReconstruct(const float stepMs[4])
{
    for (size_t i = 0; i < std::size(StepNames); ++i)
    {
        stepSums[i] += stepMs[i];
        window.steps[i] += stepMs[i];
    }
    ++stepFrames;
    ++window.stepFrames;
}

namespace
{
    // Once half a second has passed: the window's averages become what the overlay shows
    void Publish()
    {
        LARGE_INTEGER now{};
        QueryPerformanceCounter(&now);
        if (window.start == 0)
        {
            window.start = now.QuadPart;
            return;
        }
        const double ms = QpcMs(now.QuadPart - window.start);
        if (ms < ShowSeconds * 1000.0 || window.frames == 0)
            return;

        pt::Timing::OverlayData d;
        const double frames = window.frames;
        d.frameMs = static_cast<float>(ms / frames);
        const double gpuFrames = std::max(window.gpuFrames, 1u);
        d.gpuMs = static_cast<float>(window.gpu[TotalInterval] / gpuFrames);
        auto add = [&](const char* name, double value, double of, uint32_t depth, bool gpu)
        {
            if (d.count >= std::size(d.lines))
                return;
            d.lines[d.count++] = { name, static_cast<float>(value), of > 0.0 ? static_cast<float>(std::clamp(value / of, 0.0, 1.0)) : 0.0f,
                depth, gpu };
        };
        if (window.gpuFrames > 0)
            for (size_t i = 0; i < IntervalCount; ++i)
            {
                // The GPU's time outside the tracer's passes before the total: what the queue did between its frames
                if (i == TotalInterval && window.outsideFrames > 0)
                    add("outside: game, idle", window.outside / window.outsideFrames, d.gpuMs, 0, true);
                add(i == TotalInterval ? "GPU total" : Intervals[i].name, window.gpu[i] / gpuFrames, d.gpuMs, Intervals[i].depth, true);
                if (i == ReconstructInterval && window.stepFrames > 0)
                    for (size_t k = 0; k < std::size(StepNames); ++k)
                        add(StepNames[k], window.steps[k] / window.stepFrames, d.gpuMs, 1, true);
            }
        // The CPU's frame not in a span: the game itself, D3D9On12, Present
        double spans = 0.0;
        for (uint32_t i = 0; i < pt::Timing::Cpu_Count; ++i)
        {
            const double cpuMs = QpcMs(window.cpu[i]) / frames;
            add(CpuNames[i], cpuMs, d.frameMs, CpuDepth[i], false);
            spans += CpuDepth[i] == 0 ? cpuMs : 0.0;
        }
        add("other: game, present", std::max(0.0, d.frameMs - spans), d.frameMs, 0, false);

        // The worst frame: its time and its costliest line, down into the parts that took most of it
        if (window.worst > 0)
        {
            const double worstMs = QpcMs(window.worst);
            double worstSpans = 0.0;
            int best = -1;
            for (uint32_t i = 0; i < pt::Timing::Cpu_Count; ++i)
                if (CpuDepth[i] == 0)
                {
                    worstSpans += QpcMs(window.worstCpu[i]);
                    if (best < 0 || window.worstCpu[i] > window.worstCpu[best])
                        best = static_cast<int>(i);
                }
            const double otherMs = std::max(0.0, worstMs - worstSpans);
            std::string what;
            if (best < 0 || otherMs >= QpcMs(window.worstCpu[best]))
                what = fmt::format("other {:.1f}", otherMs);
            else
            {
                what = fmt::format("{} {:.1f}", CpuNames[best], QpcMs(window.worstCpu[best]));
                // Its largest part, while that is most of it
                for (int parent = best;;)
                {
                    int part = -1;
                    for (uint32_t i = parent + 1; i < pt::Timing::Cpu_Count && CpuDepth[i] > CpuDepth[parent]; ++i)
                        if (CpuDepth[i] == CpuDepth[parent] + 1 && (part < 0 || window.worstCpu[i] > window.worstCpu[part]))
                            part = static_cast<int>(i);
                    if (part < 0 || window.worstCpu[part] * 2 < window.worstCpu[parent])
                        break;
                    what += fmt::format(" > {} {:.1f}", CpuNames[part], QpcMs(window.worstCpu[part]));
                    parent = part;
                }
            }
            std::snprintf(d.notes[d.noteCount++], sizeof(d.notes[0]), "worst frame %.1f ms: %s; GPU worst %.1f",
                worstMs, what.c_str(), window.gpuWorst);
        }
        if (vgSet)
            std::snprintf(d.notes[d.noteCount++], sizeof(d.notes[0]), "vg %.2f M tris at %.0f px: seen %.2f (%.2f beside), hidden %.2f, out %.2f",
                vgSeen + vgHidden + vgOut, vgPixels, vgSeen, vgSeenOut, vgHidden, vgOut);

        shown = d;
        shownValid = true;
        window = Window{};
        window.start = now.QuadPart;
    }
}

bool pt::Timing::Overlay(OverlayData& out)
{
    if (!shownValid || !OverlayOn())
        return false;
    out = shown;
    return true;
}

pt::Timing::Span::Span(Cpu which) : which(which)
{
    if (!On())
        return;
    LARGE_INTEGER now{};
    QueryPerformanceCounter(&now);
    start = now.QuadPart;
}

pt::Timing::Span::~Span()
{
    if (start == 0)
        return;
    LARGE_INTEGER now{};
    QueryPerformanceCounter(&now);
    cpuTicks[which] += now.QuadPart - start;
    // Only a traced frame counts: the glass over the sky has a span of its own, and a render that gave up before
    // tracing is no frame (both used to count, the sky pass doubling the frame rate where the sky zone was drawn)
    const bool frame = which == Cpu_Render && frameTraced;
    if (frame)
        frameTraced = false;
    cpuFrames += frame;
    if (!OverlayOn())
        return;
    window.cpu[which] += now.QuadPart - start;
    frameCpu[which] += now.QuadPart - start;
    if (frame)
    {
        ++window.frames;
        if (lastRenderEnd != 0 && now.QuadPart - lastRenderEnd > window.worst)
        {
            window.worst = now.QuadPart - lastRenderEnd;
            std::copy(std::begin(frameCpu), std::end(frameCpu), std::begin(window.worstCpu));
        }
        std::fill(std::begin(frameCpu), std::end(frameCpu), 0);
        lastRenderEnd = now.QuadPart;
        Publish();
    }
}

void pt::Timing::SetVirtualGeometry(float seenM, float seenOutM, float hiddenM, float outM, float pixels)
{
    vgSeen = seenM;
    vgSeenOut = seenOutM;
    vgHidden = hiddenM;
    vgOut = outM;
    vgPixels = pixels;
    vgSet = true;
}
