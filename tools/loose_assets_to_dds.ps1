# Converts the PNG maps of a loose PBR folder (docs/LooseAssetLoader.md) to block-compressed DDS beside them, which the
# path tracer loads in preference to the PNGs: about a third of the video memory and no decoding or mip making in game.
#
#   _albedo     BC7_UNORM_SRGB (BC1 with -Fast)
#   _normal     BC5_UNORM      (x, y; the tracer rebuilds z)
#   _height     BC4_UNORM
#   _roughness  BC4_UNORM
#   _metalness  BC4_UNORM
#
# Needs texconv.exe (DirectXTex, https://github.com/microsoft/DirectXTex/releases): on PATH, or -Texconv <path>.
# A DDS newer than its PNG is left alone; -Force converts again. The PNGs are kept.
#
#   powershell -File tools\loose_assets_to_dds.ps1 -Root "<GameDir>\EnhancedSCCT\PBR"
#   powershell -File tools\loose_assets_to_dds.ps1 -Root build\pbr_textures -Fast
#
# A normal map in the OpenGL convention (+Y up the image) is flipped to DirectX's with -FlipNormalGreen. Do not flip a
# set whose .pbr.json says "normal_convention": "opengl": the loader flips those itself (the DDS keeps what the PNG had).

param(
    [Parameter(Mandatory = $true)][string]$Root,
    [string]$Texconv = "texconv.exe",
    [switch]$Fast,
    [switch]$Force,
    [switch]$FlipNormalGreen
)

$ErrorActionPreference = "Stop"

$tool = Get-Command $Texconv -ErrorAction SilentlyContinue
if (-not $tool) {
    Write-Error "texconv.exe not found: put it on PATH or pass -Texconv <path> (https://github.com/microsoft/DirectXTex/releases)"
}
if (-not (Test-Path -LiteralPath $Root -PathType Container)) {
    Write-Error "No folder $Root"
}

$formats = [ordered]@{
    "_albedo"    = $(if ($Fast) { "BC1_UNORM_SRGB" } else { "BC7_UNORM_SRGB" })
    "_normal"    = "BC5_UNORM"
    "_height"    = "BC4_UNORM"
    "_roughness" = "BC4_UNORM"
    "_metalness" = "BC4_UNORM"
}

$converted = 0; $skipped = 0; $failed = 0
foreach ($png in Get-ChildItem -LiteralPath $Root -Recurse -File -Filter *.png) {
    $base = [System.IO.Path]::GetFileNameWithoutExtension($png.Name)
    $suffix = $formats.Keys | Where-Object { $base.EndsWith($_, [System.StringComparison]::OrdinalIgnoreCase) } | Select-Object -First 1
    if (-not $suffix) { continue }
    $dds = Join-Path $png.DirectoryName ($base + ".dds")
    if (-not $Force -and (Test-Path -LiteralPath $dds) -and (Get-Item -LiteralPath $dds).LastWriteTimeUtc -ge $png.LastWriteTimeUtc) {
        $skipped++
        continue
    }
    $format = $formats[$suffix]
    # -m 0: the whole mip chain. The base colour is sRGB in and out, so its mips are filtered in linear light; the data
    # maps (UNORM formats) are kept as stored
    $arguments = @("-nologo", "-y", "-m", "0", "-f", $format, "-o", $png.DirectoryName)
    if ($suffix -eq "_albedo") {
        $arguments += "-srgb"
        if (-not $Fast) { $arguments += @("-bc", "q") }
    }
    if ($suffix -eq "_normal" -and $FlipNormalGreen) {
        $arguments += "-inverty"
    }
    $arguments += $png.FullName
    & $tool.Source @arguments | Out-Null
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $dds)) {
        Write-Warning "Not converted: $($png.FullName)"
        $failed++
        continue
    }
    $converted++
}
Write-Host "Converted $converted, up to date $skipped, failed $failed"
if ($failed -gt 0) { exit 1 }
