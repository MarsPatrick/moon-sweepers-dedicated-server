# Install the Moon Dedicated client

## Requirements

- An owned Steam copy of **Moon Sweepers 1.1.2** on **Windows x64**. The game is the only separate requirement.
- **Steam running and online** when joining a server.
- **moon-client.zip** includes **BepInEx 6 IL2CPP be.793**, the Moon Sweepers patcher (`MoonSweepers.ModEngine.dll`), `MoonDedicated.dll` and `MoonLoaderCompatibility.dll`. No separate BepInEx download is needed.
- A compatible dedicated server, its address/query port, and its password if required. Use matching client/server releases and install any additional mods required by the host.
- **For Vortex installation only:** [Vortex](https://www.nexusmods.com/about/vortex/) and the [Moon Sweepers Vortex Extension](https://www.nexusmods.com/site/mods/2517). Vortex is optional for manual installation.

BepInEx, the patcher and mods are bundled in the client ZIP; only the game is separate. Vortex is only needed for Vortex installation.

## Installation instructions

### With Vortex

1. Install Vortex and the [Moon Sweepers Vortex Extension](https://www.nexusmods.com/site/mods/2517), then select Moon Sweepers as a managed game. Restart Vortex if the extension requests it.
2. Download this mod using **Mod Manager Download**, or use Vortex's **Install From File** to select `moon-client.zip`. Keep the ZIP intact when importing it into Vortex; it already contains BepInEx be.793.
3. Enable the mod and **Deploy Mods**. The ZIP installs BepInEx, the client plugin, compatibility patcher and Moon Sweepers patcher into their respective folders; no PowerShell script is needed.
4. Start Steam and Moon Sweepers. Select **JOIN SERVER**, below **QUIT GAME**.

### Manually

1. Extract `moon-client.zip` and copy its `BepInEx` folder (plus `winhttp.dll`, `doorstop_config.ini` and `.doorstop_version`) into your own Moon Sweepers game folder, merging or overwriting files when prompted. It already contains BepInEx be.793 and all three DLLs.
2. Confirm that the files are in these locations relative to your game folder:

   ```text
   winhttp.dll
   doorstop_config.ini
   BepInEx/core/BepInEx.Core.dll
   BepInEx/plugins/MoonDedicated/MoonDedicated.dll
   BepInEx/patchers/MoonDedicated/MoonLoaderCompatibility.dll
   BepInEx/patchers/MoonSweepers.ModEngine/MoonSweepers.ModEngine.dll
   ```

3. Start Steam and the game, then select **JOIN SERVER**.

When upgrading, close the game first and keep only one active copy of each included DLL. Remove older manual copies of these DLLs from other locations before switching to Vortex.

## Connect

Add a label and the host's address/query port, for example `play.example.com:27026`. Save, select the entry, refresh its details and choose **Join server**. Enter the password if required.

The browser stays inside the game. No external browser executable is required. Saved servers can be edited, deleted or marked as favourites. Passwords are not saved in that list; the transient join request is deleted when the mod reads it. Mouse navigation and keyboard text entry are supported; controller navigation is not implemented.

For a server on the same PC, use `127.0.0.1:27026` and wait for its host console to report READY. Other players need the host's reachable address, not `127.0.0.1`. The original **JOIN GAME** entry continues to use Steam lobbies.

Use matching client/server releases and install any required mods before joining. If the menu entry is missing, inspect `BepInEx/LogOutput.log` for plugin/patcher errors and verify the supported game version. Connection results and logs are under `BepInEx/moon-ds/`.

This ZIP contains BepInEx 6 IL2CPP be.793, the client plugin, loader compatibility DLL, the Moon Sweepers patcher and installation instructions. Only the game is not included. The compatibility DLL repairs malformed generated Unity module metadata while preserving backups; it leaves warning/error logging enabled. Licence and third-party acknowledgments are included separately.
