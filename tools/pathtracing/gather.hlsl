// Geometry gather: reads a D3D9 draw's raw vertex and index buffers and writes the unified vertex format
// (float3 position, float3 normal, float2 uv) and a uint triangle list with indices relative to the first
// vertex written. One thread handles vertex i and triangle i.

#define RS "RootConstants(num32BitConstants=32, b0), SRV(t0), SRV(t1), SRV(t2), SRV(t3), UAV(u0), UAV(u1), SRV(t4), SRV(t5), SRV(t6)"

cbuffer Draw : register(b0)
{
    uint posOffset, posStride, posType, posLimit;   // offset of the attribute in vertex 0, in bytes; limit = buffer size
    uint nrmOffset, nrmStride, nrmType, nrmLimit;
    uint uvOffset,  uvStride,  uvType,  uvLimit;
    uint indexMode;      // 0 non-indexed, 2 16-bit, 4 32-bit
    uint indexLimit;
    uint primitive;      // D3DPRIMITIVETYPE: 4 list, 5 strip, 6 fan
    uint primCount;
    uint startIndex;     // first index, or first vertex of a non-indexed draw
    uint firstVertex;    // absolute vertex number of output vertex 0
    uint minIndex;       // index value of output vertex 0 (indexed draws)
    uint numVertices;
    uint outVertexBase;  // in vertices
    uint outIndexBase;   // in indices
    uint skinRowCount;
    float surfaceOffset;   // decals: push vertices along their normal so they never z-fight the surface below
    uint boneIndexOffset, boneIndexStride, boneIndexType, boneIndexLimit;
    uint weightOffset, weightStride, weightType, weightLimit;
};

ByteAddressBuffer posBuffer   : register(t0);
ByteAddressBuffer nrmBuffer   : register(t1);
ByteAddressBuffer uvBuffer    : register(t2);
ByteAddressBuffer indexBuffer : register(t3);
ByteAddressBuffer boneIndices : register(t4);
ByteAddressBuffer boneWeights : register(t5);
StructuredBuffer<float4> boneRows : register(t6);
RWByteAddressBuffer outVertices : register(u0);
RWByteAddressBuffer outIndices  : register(u1);

// D3DDECLTYPE
#define T_FLOAT1    0
#define T_FLOAT2    1
#define T_FLOAT3    2
#define T_FLOAT4    3
#define T_D3DCOLOR  4
#define T_UBYTE4    5
#define T_SHORT2    6
#define T_SHORT4    7
#define T_UBYTE4N   8
#define T_SHORT2N   9
#define T_SHORT4N   10
#define T_USHORT2N  11
#define T_USHORT4N  12
#define T_UDEC3     13
#define T_DEC3N     14
#define T_FLOAT16_2 15
#define T_FLOAT16_4 16
#define T_UNUSED    17

uint AttributeSize(uint type)
{
    switch (type)
    {
    case T_FLOAT1: case T_D3DCOLOR: case T_UBYTE4: case T_SHORT2: case T_UBYTE4N: case T_SHORT2N:
    case T_USHORT2N: case T_UDEC3: case T_DEC3N: case T_FLOAT16_2:
        return 4;
    case T_FLOAT2: case T_SHORT4: case T_SHORT4N: case T_USHORT4N: case T_FLOAT16_4:
        return 8;
    case T_FLOAT3:
        return 12;
    case T_FLOAT4:
        return 16;
    default:
        return 0;
    }
}

int Signed16(uint bits)
{
    return int(bits << 16) >> 16;
}

int Signed10(uint bits)
{
    return int(bits << 22) >> 22;
}

float4 Bytes(uint v)
{
    return float4(v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, v >> 24);
}

float4 Shorts(uint2 v)
{
    return float4(Signed16(v.x & 0xFFFF), Signed16(v.x >> 16), Signed16(v.y & 0xFFFF), Signed16(v.y >> 16));
}

float4 UShorts(uint2 v)
{
    return float4(v.x & 0xFFFF, v.x >> 16, v.y & 0xFFFF, v.y >> 16);
}

// The attribute as the vertex shader would see it; components it lacks read as 0 (w as 1)
float4 Decode(ByteAddressBuffer buffer, uint address, uint limit, uint type)
{
    const uint bytes = AttributeSize(type);
    if (bytes == 0 || address + bytes > limit || (address & 3) != 0)
        return float4(0, 0, 0, 1);

    switch (type)
    {
    case T_FLOAT1:    return float4(asfloat(buffer.Load(address)), 0, 0, 1);
    case T_FLOAT2:    return float4(asfloat(buffer.Load2(address)), 0, 1);
    case T_FLOAT3:    return float4(asfloat(buffer.Load3(address)), 1);
    case T_FLOAT4:    return asfloat(buffer.Load4(address));
    case T_D3DCOLOR:  return Bytes(buffer.Load(address)).zyxw / 255.0;   // stored B,G,R,A, read as R,G,B,A
    case T_UBYTE4:    return Bytes(buffer.Load(address));
    case T_UBYTE4N:   return Bytes(buffer.Load(address)) / 255.0;
    case T_SHORT2:    return float4(Shorts(uint2(buffer.Load(address), 0)).xy, 0, 1);
    case T_SHORT4:    return Shorts(buffer.Load2(address));
    case T_SHORT2N:   return float4(max(Shorts(uint2(buffer.Load(address), 0)).xy / 32767.0, -1.0), 0, 1);
    case T_SHORT4N:   return max(Shorts(buffer.Load2(address)) / 32767.0, -1.0);
    case T_USHORT2N:  return float4(UShorts(uint2(buffer.Load(address), 0)).xy / 65535.0, 0, 1);
    case T_USHORT4N:  return UShorts(buffer.Load2(address)) / 65535.0;
    case T_FLOAT16_2:
    {
        const uint v = buffer.Load(address);
        return float4(f16tof32(v), f16tof32(v >> 16), 0, 1);
    }
    case T_FLOAT16_4:
    {
        const uint2 v = buffer.Load2(address);
        return float4(f16tof32(v.x), f16tof32(v.x >> 16), f16tof32(v.y), f16tof32(v.y >> 16));
    }
    case T_UDEC3:
    {
        const uint v = buffer.Load(address);
        return float4(v & 0x3FF, (v >> 10) & 0x3FF, (v >> 20) & 0x3FF, 1);
    }
    case T_DEC3N:
    {
        const uint v = buffer.Load(address);
        return float4(max(float3(Signed10(v), Signed10(v >> 10), Signed10(v >> 20)) / 511.0, -1.0), 1);
    }
    default:
        return float4(0, 0, 0, 1);
    }
}

// Unsigned normalized encodings store a normal as n * 0.5 + 0.5
float3 DecodeNormal(uint vertex)
{
    const uint type = nrmType & 0xFFu;
    if (type == T_UNUSED)
        return 0;

    float3 n = Decode(nrmBuffer, nrmOffset + vertex * nrmStride, nrmLimit, type).xyz;
    if (type == T_D3DCOLOR || type == T_UBYTE4N || type == T_USHORT2N || type == T_USHORT4N)
        n = n * 2.0 - 1.0;
    else if (type == T_UDEC3)
        n = n / 511.5 - 1.0;

    const float len = length(n);
    return len > 1e-4 ? n / len : 0;
}

bool ReadIndex(uint slot, out uint value)
{
    const uint address = (startIndex + slot) * indexMode;
    value = 0;
    if (address + indexMode > indexLimit)
        return false;

    if (indexMode == 2)
    {
        const uint word = indexBuffer.Load(address & ~3u);
        value = (address & 2) ? (word >> 16) : (word & 0xFFFF);
    }
    else
    {
        value = indexBuffer.Load(address);
    }
    return true;
}

// Index of a triangle corner, relative to output vertex 0; false when it is out of range
bool Corner(uint slot, out uint local)
{
    if (indexMode == 0)
    {
        local = slot;
        return slot < numVertices;
    }

    uint index;
    const bool ok = ReadIndex(slot, index);
    local = index - minIndex;
    return ok && index >= minIndex && local < numVertices;
}

void SkinVertex(uint vertex, inout float4 position, inout float3 normal)
{
    const float4 indices = Decode(boneIndices, boneIndexOffset + vertex * boneIndexStride, boneIndexLimit, boneIndexType);
    const float4 weights = Decode(boneWeights, weightOffset + vertex * weightStride, weightLimit, weightType);
    float4 row0 = 0, row1 = 0, row2 = 0;
    [unroll]
    for (uint i = 0; i < 4; ++i)
    {
        // Retail VS uses mova after multiplying the decoded BLENDINDICES by c2.w (768).
        const uint row = (uint)round(indices[i] * 768.0f);
        if (weights[i] != 0 && row <= skinRowCount - 3)
        {
            row0 += weights[i] * boneRows[row];
            row1 += weights[i] * boneRows[row + 1];
            row2 += weights[i] * boneRows[row + 2];
        }
    }
    position.xyz = float3(dot(position, row0), dot(position, row1), dot(position, row2));
    normal = float3(dot(normal, row0.xyz), dot(normal, row1.xyz), dot(normal, row2.xyz));
}

// nrmType bit: the attribute is the vertex colour, stored packed (RGBA8 in the normal's first word) instead of a
// normal: the sky zone's draws, which are coloured by it and lit by nothing (pt_shared.hlsli SkyVertexColour)
#define NRM_VERTEX_COLOUR 0x100u
// nrmType bit: glass the game colours per vertex. The colour comes in the bone index slot (an unskinned draw's), and is
// stored beside the normal, which is packed octahedral as two snorm16 (pt_shared.hlsli LoadTriangle, VertexColour)
#define NRM_WITH_COLOUR 0x200u

uint PackNormal(float3 n)
{
    if (dot(n, n) < 1e-8)
        return 0x80008000u;   // no normal: -32768 twice, which no normal packs to
    n /= abs(n.x) + abs(n.y) + abs(n.z);
    float2 e = n.xy;
    if (n.z < 0.0)
        e = (1.0 - abs(n.yx)) * select(n.xy >= 0.0, 1.0, -1.0);
    const int2 q = int2(round(clamp(e, -1.0, 1.0) * 32767.0));
    return (uint(q.x) & 0xFFFFu) | (uint(q.y) << 16);
}

// posType bit: the game's ocean grid (pt_scene.hpp DrawPacket::grid). The position is a grid point (u, v), which rows 0
// and 1 of boneRows place and row 2 clamps, as the game's vertex shader does (pt_capture.cpp OceanGrid)
#define POS_GRID 0x100u

void GatherVertex(uint v)
{
    const uint vertex = firstVertex + v;
    float4 position = Decode(posBuffer, posOffset + vertex * posStride, posLimit, posType & 0xFFu);
    if ((posType & POS_GRID) != 0u)
    {
        const float3 g = float3(position.xy, 1.0);
        const float2 xy = min(max(float2(dot(g, boneRows[0].xyz), dot(g, boneRows[1].xyz)), boneRows[2].xy), boneRows[2].zw);
        position = float4(xy, 0.0, 1.0);
    }
    if ((nrmType & NRM_VERTEX_COLOUR) != 0u)
    {
        const uint type = nrmType & 0xFFu;
        const float4 c = type == T_UNUSED ? 1.0 : saturate(Decode(nrmBuffer, nrmOffset + vertex * nrmStride, nrmLimit, type));
        const uint4 b = uint4(round(c * 255.0));
        float2 tc = 0;
        if (uvType != T_UNUSED)
            tc = Decode(uvBuffer, uvOffset + vertex * uvStride, uvLimit, uvType).xy;
        const uint at = (outVertexBase + v) * 32;
        outVertices.Store3(at, asuint(position.xyz));
        outVertices.Store3(at + 12, uint3(b.r | (b.g << 8) | (b.b << 16) | (b.a << 24), 0u, 0u));
        outVertices.Store2(at + 24, asuint(tc));
        return;
    }
    float3 normal = DecodeNormal(vertex);
    if (skinRowCount >= 3)
        SkinVertex(vertex, position, normal);
    position.xyz += normal * surfaceOffset;
    float2 uv = 0;
    if (uvType != T_UNUSED)
        uv = Decode(uvBuffer, uvOffset + vertex * uvStride, uvLimit, uvType).xy;

    const uint address = (outVertexBase + v) * 32;
    outVertices.Store3(address, asuint(position.xyz));
    if ((nrmType & NRM_WITH_COLOUR) != 0u)
    {
        const float4 c = boneIndexType == T_UNUSED ? 1.0
            : saturate(Decode(boneIndices, boneIndexOffset + vertex * boneIndexStride, boneIndexLimit, boneIndexType));
        const uint4 b = uint4(round(c * 255.0));
        outVertices.Store3(address + 12, uint3(PackNormal(normal), b.r | (b.g << 8) | (b.b << 16) | (b.a << 24), 0u));
    }
    else
        outVertices.Store3(address + 12, asuint(normal));
    outVertices.Store2(address + 24, asuint(uv));
}

void GatherTriangle(uint t)
{
    uint3 slots;
    if (primitive == 5)        // strip: every other triangle has its winding reversed
        slots = (t & 1) ? uint3(t, t + 2, t + 1) : uint3(t, t + 1, t + 2);
    else if (primitive == 6)   // fan
        slots = uint3(0, t + 1, t + 2);
    else
        slots = uint3(t * 3, t * 3 + 1, t * 3 + 2);

    uint3 tri;
    const bool ok = Corner(slots.x, tri.x) && Corner(slots.y, tri.y) && Corner(slots.z, tri.z);

    // Degenerate triangles (strip joins) and broken ones collapse to a point, which rays never hit
    if (!ok || tri.x == tri.y || tri.y == tri.z || tri.x == tri.z)
        tri = 0;

    outIndices.Store3((outIndexBase + t * 3) * 4, tri);
}

[RootSignature(RS)]
[numthreads(64, 1, 1)]
void main(uint3 id : SV_DispatchThreadID)
{
    if (id.x < numVertices)
        GatherVertex(id.x);
    if (id.x < primCount)
        GatherTriangle(id.x);
}
