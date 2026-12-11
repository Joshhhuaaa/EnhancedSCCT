# Notes for an installer

What an installer for EnhancedSCCT has to do beyond copying files.

## Make the game executable large-address-aware

`System\splintercell3.exe` is a 32-bit program without the `IMAGE_FILE_LARGE_ADDRESS_AWARE` flag, so Windows gives it
2 GB of address space. The game, D3D9On12, the GPU driver and the path tracer all share it, and with path tracing on
it runs out: pipeline creation and buffer allocations fail with `E_OUTOFMEMORY` (`8007000E`), and the path tracer
switches itself off or the game closes. With the flag set, 64-bit Windows gives the process 4 GB.

Measured on the lighthouse level with path tracing on (the plugin's `PathTracing: address space ...` log lines):

| | Free at start | Largest free block | Free in the level |
|---|---|---|---|
| Without the flag | about 1.1 GB | 555 MB | 0.3 to 0.7 GB |
| With the flag | about 3.2 GB | 2 GB | 2.6 to 2.8 GB |

### The change

It is one bit in the PE file header:

1. Read the 32-bit little-endian value at file offset `0x3C`. This is `e_lfanew`, the offset of the PE header.
2. Check that the 4 bytes there are `PE\0\0` (`50 45 00 00`).
3. The COFF `Characteristics` field is the 16-bit little-endian value at `e_lfanew + 22` (4 bytes of signature,
   then 18 bytes into the file header).
4. Set bit `0x0020` (`IMAGE_FILE_LARGE_ADDRESS_AWARE`) in it. For the Steam release the value goes from `0x010E` to
   `0x012E`.

Nothing else needs to change. Windows does not check the PE checksum of an application executable, so leaving it
alone is fine. `editbin /LARGEADDRESSAWARE splintercell3.exe` from the MSVC tools does the same thing.

### What the installer should do

- Skip the patch when the bit is already set, so running the installer again changes nothing.
- Back up the original first. During development it was kept as `System\splintercell3.exe.pre-laa.bak`.
- Patch only an executable whose PE signature checks out, and leave it untouched otherwise.
- Expect the patch to be undone: Steam's "Verify integrity of game files" puts the original executable back. Repair
  runs of the installer should check the bit again.
- Uninstalling should restore the backup, or clear the bit.

### Checking it

PowerShell, to read the flag:

```powershell
$b = [IO.File]::ReadAllBytes('...\System\splintercell3.exe')
$pe = [BitConverter]::ToInt32($b, 0x3C)
'{0:X4}' -f [BitConverter]::ToUInt16($b, $pe + 22)   # 012E when set, 010E when not
```

In the game, `System\plugins\EnhancedSCCT.log` has `PathTracing: address space before the path tracer: free ...`.
That reads about 3100 MB or more with the flag and about 1100 MB without it.
