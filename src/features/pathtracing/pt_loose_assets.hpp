#pragma once

// Loose assets for the path tracer (docs/LooseAssetLoader.md): PBR texture sets that replace an original texture and
// glTF meshes that replace an original static mesh, read from files beside the game instead of its archives. Only the
// path tracer's materials and geometry use them; the game's own rendering never sees them.
//
// This header is the capture side's (the game's render thread, where materials and actors are read). The backend's side
// is in pt_backend_internal.hpp (pt::bk::Loose*).

#include <d3d9.h>
#include <string>
#include <vector>

namespace pt::Loose
{
    // Settings from EnhancedSCCT_PathTracing.ini (the map's section over [Default]), read again at each map change and
    // each change to the file
    bool TexturesOn();
    bool MeshesOn();

    // Package.Group.Name of a UObject, from its outers; empty when it cannot be read
    std::string ObjectPath(const void* object);

    // pt_material.cpp: the base texture a material draws with, its D3D9 texture and its Texture object. Looks for a set
    // under the texture's name (and its _HI / LinkedHiResTexture twin) the first time the D3D9 texture is seen.
    void NoteBaseTexture(IDirect3DBaseTexture9* d3d, const void* textureObject);

    // pt_lights.cpp: the static meshes the level's actors stand with, at the level's start: their replacements are
    // looked for and loaded before the game draws them
    void PrefetchMeshes(const std::vector<std::string>& meshNames);
}
