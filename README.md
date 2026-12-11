# <img width="32" height="32" alt="SCCT" src="https://github.com/user-attachments/assets/635d6394-eff0-4ca3-8821-e4063f1911cd"/> Enhanced SCCT
A major patch for Splinter Cell: Chaos Theory, fixing bugs and adding gameplay improvements.

For a full list of patch notes, refer to the [Patch Notes](PatchNotes.md) page.

[![Discord](https://img.shields.io/discord/1371978442194817254?color=%237289DA&label=Members&logo=discord&logoColor=white)](https://discord.gg/k6mZJcfjSh)

If you'd like to donate, all contributions are appreciated.
<div align="left">
  <a href="https://www.paypal.com/donate/?hosted_button_id=UB67N4GNTCEZ6">
    <img src="https://github.com/user-attachments/assets/6a8878e8-3ae8-48e5-8d2a-ae367c71df10" width="256" alt="PayPal"/>
  </a>
</div>

## Installation
The latest version of Enhanced SCCT can be found in the [Releases](https://github.com/Joshhhuaaa/EnhancedSCCT/releases) page. Please note that saves from Enhanced SCCT are not compatible with the original version of the game.

### Game Setup
- After downloading Enhanced SCCT, extract the contents to your Splinter Cell: Chaos Theory directory and overwrite all existing files when prompted.
- You can adjust additional settings in the Enhanced tab within the in-game settings, or in `EnhancedSCCT.ini` located in the `System/plugins` folder.

### Experimental DX12 path tracing

Open **Settings → Display → Advanced**, enable **Path Tracing**, apply the change, and restart the game. The option requires Windows 10 or later, D3D9On12 and a compatible DXR 1.1 GPU. EnhancedSCCT checks the adapter when it opens the settings page. The default renderer is Direct3D 9.

The DX12 renderer traces direct lighting, shadows, diffuse bounces and glossy reflections on supported opaque and alpha-tested geometry. It captures the current pose of characters using the game's retail skinning shaders. Supported SM3 basic materials use their authored normal and specular maps. Directly visible surfaces take their colour, normal maps, specular and reflection strength from the game's own shaders, and spotlights cast the textures the game projects for them. Water and glass are traced: they reflect and refract the traced scene, lit as the game's own glass shaders light them. Fog is the game's own distance fog, and the scene's lights shine through it, with shadows. The game draws menus, HUD elements and the other translucent effects. Set `PathTracingNativeWaterGlass = 1` to have the game draw water and glass instead, or `PathTracingRasterAlbedo = 0` to use the traced materials for opaque surfaces. Adjust `PathTracingBounces` (0–4), `PathTracingSamples` (1–8) or `PathTracingDenoiser` (0 or 1) under `[Graphics]` in `System/plugins/EnhancedSCCT.ini`. For a split view of the native and traced images, set `PathTracingDebugView = 5`.

> [!NOTE]
> Your original saves will not be deleted, but they will appear as missing. Enhanced intentionally hides them because they aren't compatible with this version.

## Linux / Steam Deck Installation
**This section is intended for Linux only, and should be skipped if installing on Windows.**

Enhanced SCCT and [DSOAL](https://github.com/kcat/dsoal) won't load without a DLL override in your Wine prefix.

To add the DLL override in Steam, right-click the game in the library and select `Properties`.

In the General tab, add the following to the launch options:
```
WINEDLLOVERRIDES="dinput8,dsound=n,b" %command%
```

## <img width="32" height="32" alt="UnrealEd" src="https://github.com/user-attachments/assets/826f7570-2712-4766-ba12-ce1646f6fbd5"/> UnrealEd
Enhanced SCCT includes a rebuilt UnrealEd, which allows you to create custom maps or edit any of the game's content. To open it, run `UnrealEd.exe` located in the `System` folder.

<img width="2560" height="1410" alt="UnrealEd" src="https://github.com/user-attachments/assets/c260fda7-b18b-4431-9015-08826bb58ae5"/>

> [!NOTE]
> If the game's files have not been extracted from `dynamic-pc.umd`, UnrealEd will prompt you to extract them on launch. This is highly recommended, as it allows you to browse all of the game's files on disk.

## <img width="32" height="32" alt="reDARE" src="https://github.com/user-attachments/assets/516a1811-613a-4fa1-b255-5ef6c5c5e545"/> reDARE
Enhanced SCCT includes [reDARE](https://github.com/Joshhhuaaa/reDARE), a sound editor for Splinter Cell's DARE audio engine. It allows you to browse, play, and extract the game's sounds, as well as build or edit sound banks for custom maps.

- Run `reDARE.exe` located in the `System` folder, or press the Sound Editor button in the UnrealEd toolbar.
- reDARE automatically finds the game's sounds in `Data/Sounds`, or inside `dynamic-pc.umd` if the game files have not been extracted.

<img width="2560" height="1410" alt="reDARE" src="https://github.com/user-attachments/assets/adc529a6-c161-4242-bd71-eda2b0f7aa0b"/>

For more information, refer to the [reDARE](https://github.com/Joshhhuaaa/reDARE) page.

## Playing Online
Ubisoft discontinued Chaos Theory's servers in April 2016, which removed the ability to play Coop online. Enhanced SCCT restores online Coop through Steam and LAN Sessions. No third-party programs are needed to play online.

### Steam
If you're playing the Steam version, you can join your friends directly through Steam:
- Once your friend has created a Coop game session, select Join Game on their Steam profile, or have them send you an invite through the Steam overlay.

> [!NOTE]
> Steam is only used to find your friend's session. The game still connects directly to the host, so the host must have their ports forwarded (see [Hosting a Game Session](#hosting-a-game-session) below).

### IP Join
LAN Sessions now have the functionality to connect over the internet via IP address. This works with any version of the game.
- Navigate to Coop > LAN > Join Game and select IP Join.
- Enter the host's IP address and select Connect.
- The last address you've entered is saved in `DirectConnect` in `EnhancedSCCT.ini`. When set, the host's session will also appear in the LAN Games List automatically.

### Hosting a Game Session
When hosting a game session, if UPnP (Universal Plug and Play) is enabled on your router, the ports will be forwarded automatically. UPnP can be configured by editing `UPnP` in `EnhancedSCCT.ini`. However, if you prefer to keep UPnP disabled, you will need to manually port forward to allow other players to connect to your game:

| Protocol | Port  | Description  |
|----------|-------|--------------|
| UDP      | 9100  | Query        |
| UDP      | 9102  | Voice Chat   |
| UDP      | 9103  | Game         |

If there are conflicts within your network, you can adjust the port numbers by editing `GamePort` and `VoicePort` in `EnhancedSCCT.ini`.

> [!TIP]
> The host's settings for Tick Rate, Input Delay, Randomize Lockpick, and Normalized Movement are used for both players.
