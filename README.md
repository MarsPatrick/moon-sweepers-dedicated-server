# Moon Sweepers Dedicated Server

An unofficial dedicated server for **Moon Sweepers 1.1.2**, with a server browser **inside the game**. Host on your own PC or manage a server through the **AMP control panel**. Server packages are available for Windows and Linux. The host runs the real game headlessly and uses an anonymous Steam game-server identity.

![JOIN SERVER in the main menu](docs/images/main-menu-join-server.jpg)

You must own Moon Sweepers. Game files are **not bundled**; BepInEx 6 IL2CPP be.793, the Moon Sweepers patcher and mods are included. This project is not affiliated with the game's developers or Valve.

## Choose a download

Open this repository's [**Releases** page](https://github.com/MystifiedSky/moon-sweepers-dedicated-server/releases) and download the latest matching package. Use client and server files from the same release.

| Purpose | Download |
|---|---|
| Join a server | **moon-client.zip** |
| Host on Windows, including a local test | **moon-ds-windows-x86_64.zip** |
| Host on Linux with Docker or Podman (no clone) | **moon-ds-docker.zip** |
| Host on Linux without Docker | **moon-ds-linux-x86_64.zip** |
| Host through the AMP control panel | Use the template in `amp/`; AMP downloads the package for its host operating system |

For Vortex, import the client ZIP directly. For manual installation or hosting, extract the appropriate ZIP first. Each download has a matching `.sha256` checksum. Download release assets rather than GitHub's automatically generated **Source code** ZIPs. The main-branch release workflow builds the client and server packages together.

## Client requirements

- An owned Steam copy of **Moon Sweepers 1.1.2** on **Windows x64**. The game is the only separate requirement.
- **Steam running and online** when joining a server.
- **moon-client.zip** includes **BepInEx 6 IL2CPP be.793**, the Moon Sweepers patcher (`MoonSweepers.ModEngine.dll`), `MoonDedicated.dll` and `MoonLoaderCompatibility.dll`. No separate BepInEx download is needed.
- A compatible dedicated server, its address/query port, and its password if required. Use matching client/server releases and install any additional mods required by the host.
- **For Vortex installation only:** [Vortex](https://www.nexusmods.com/about/vortex/) and the [Moon Sweepers Vortex Extension](https://www.nexusmods.com/site/mods/2517). Vortex is optional for manual installation.

BepInEx, the patcher and mods are bundled in the client ZIP; only the game is separate. Vortex is only needed for Vortex installation.

## Join a server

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

### Connect

![The dedicated server browser](docs/images/server-browser.jpg)

**JOIN SERVER** opens a screen built with the game's own menu kit, like *Saved worlds*. Choose **Add server**, enter a name and the host's address, such as `play.example.com:27026`, then **Save**. Every saved server is checked when the screen opens (players, game version, password, status); **Refresh** checks them again. Select a server and choose **JOIN**: if it needs a password, a prompt asks for it. A loader shows the connection steps and goes away with the reason if the join fails; **Cancel join** stops it. **Delete** asks for a second click. **BACK** or Escape returns to the main menu.

If the game's menu kit is not available (for example after a game update renamed it), the mod falls back to its plain IMGUI browser; `MOON_BROWSER_IMGUI=1` forces that fallback.

The browser, saved list and connection controls run inside the mod. No separate program needs to be open. The host supplies the address; there is no automatic public directory. **JOIN GAME** continues to use the original Steam lobby system. Required mods and versions are checked again by the server.

For the client ZIP's instructions, see [the client guide](docs/CLIENT.md). The [Nexus listing text](docs/NEXUS-DESCRIPTION.md) includes installation steps, requirements and credits.

## Host on your Windows PC

1. Prepare your installed game by extracting `moon-client.zip` into it (BepInEx be.793, patcher and mods included). Keep Steam running for local testing.
2. Extract the Windows server package into a writable folder of your choice. Keep the executable, `mod` and other extracted folders together.
3. Run **moon-server.exe**. On first run it finds your installed game, or asks for its folder, then creates a separate server copy. Later runs reuse the same world and settings.
4. Wait for **[moon-ds] READY** in the console. In your game, join **127.0.0.1:27026**.
5. To shut down, type **stop** in the server console and wait for **STOPPED**. This saves first and makes a stop-backup. Avoid closing the console forcibly.

The first run creates:

| Path beside moon-server.exe | Purpose |
|---|---|
| `server/server.properties` | Name, ports, password, mods and other settings |
| `server/game/` | Separate game installation used by the server |
| `server/data/world/MoonSessions/slot-normal-N/` | Server-owned world save |
| `server/data/backups/` | Backup ZIPs |
| `server/data/runtime/` | Status, command queue and logs |

Your client and server can run on the same Windows account. Server worlds are isolated from personal client saves. For multiple instances, configure separate game and data folders and different ports. Password and Steam-ID allow-list protection are **disabled by default** when their settings are blank.

A localhost test needs no router forwarding. Other players use your host's reachable address and query port. Allow the host through the appropriate firewall profile and forward the configured query UDP port when hosting behind a router. Gameplay uses Steam networking. A Windows host without a running Steam client needs Valve's Steamworks redistributable (SteamCMD app 1007); see [installation](docs/INSTALL.md).

## Host through the AMP control panel

The `amp/` folder contains an **AMP Generic-module template** for hosting and managing the dedicated server inside AMP. The template declares Windows and Linux host support; choose the host operating system that your AMP installation uses.

1. Import the template files from `amp/` into AMP and create a **Moon Sweepers (Dedicated)** instance.
2. Set **Release Repository** to this project's GitHub `owner/repository`, where the release packages are published.
3. In the instance's installation settings, select a prepared game folder (extract `moon-client.zip` into a game copy so it has BepInEx and the included patcher).
4. **Update** the instance, then **Start** it. Wait for **[moon-ds] READY** in the AMP console.
5. Use AMP to manage server settings, start/stop, console commands and scheduled saves/backups.

The template downloads the server package for the AMP host's operating system. On Linux, the Windows game runs through Wine and Xvfb. See [AMP setup details](docs/INSTALL.md#host-with-amp) and [all settings](docs/CONFIG.md). AMP deployment still needs runtime acceptance testing.

## Host on Linux without AMP

Linux runs the Windows game through **64-bit Wine and Xvfb**. Prepare an owned game copy by extracting `moon-client.zip` into it (BepInEx be.793 and patcher included), then configure and start the manager:

```sh
./moon-ds init
# Edit server.properties: MOON_GAME_DIR, MOON_DATA_DIR and optional settings.
./moon-ds serve --config server.properties
```

See [Linux installation details](docs/INSTALL.md#host-on-linux) for prerequisites and [all settings](docs/CONFIG.md) for configuration options.

## Host with Docker or Podman (Linux)

Download **moon-ds-docker.zip** from the release page, extract it, and run `docker compose up` (or `podman compose up`). No repository clone or build tools are needed. On first start the container:

1. downloads SteamCMD into the data volume;
2. asks interactively for a Steam account that owns Moon Sweepers (password / Steam Guard included);
3. downloads the game (app 5335510, Windows build) into the game volume;
4. installs BepInEx 6 IL2CPP be.793, the server mod and the included patcher from the release, then starts the server.

The first run must be in the foreground: the container prints what it needs and asks for your Steam username, then SteamCMD asks for your password (not shown) and Steam Guard if required. Later starts skip the download and can use `-d`. The container prints step-by-step login instructions. Copy `.env.example` to `.env` and set `STEAM_USER` to skip the username prompt, `MOON_UPDATE_GAME=1` to update the game through SteamCMD. Server data (world, backups, `server.properties`, SteamCMD login cache) lives in `./data` next to `compose.yml`, so you can back it up or edit `data/server.properties` directly; override `DATA_DIR` to move it. The game install lives in `./game` next to `compose.yml`; override `GAME_DIR` to move it. Every `MOON_*` setting can be passed as an environment variable.

```sh
unzip moon-ds-docker.zip -d moon-ds
cd moon-ds
MOON_SERVER_PASSWORD=change-me docker compose up
```

* Both folders default next to `compose.yml`: `./game` holds the game, BepInEx and its interop cache/logs; `./data` holds the world, backups, `server.properties`, SteamCMD login cache and the Wine prefix. Back up or edit them directly from the host. Override `GAME_DIR`/`DATA_DIR` to move them. The container runs as UID 1000.
* UDP 27025 (game) and 27026 (query) are published. Every `MOON_*` setting can be passed as an environment variable.
* The game itself is **never** in the image. BepInEx and the Moon Sweepers patcher are downloaded/installed into `GAME_DIR` automatically on first start.
* `docker stop` sends SIGTERM, which `moon-ds` treats as `stop`: the world is saved and backed up first (`stop_grace_period: 150s`).
* Console commands: `docker exec <container> /opt/moon/moon-ds send save` (`status`, `players`, `backup`, `say <text>`, `kick <steamid>`). On Docker Desktop bind mounts the runtime lock is not visible to `docker exec`, so `send` reports "not running" there; native Docker works.
* When the game updates, copy the new game files over `GAME_DIR` (keep its `BepInEx/` folder) and restart: the Nexus patcher regenerates interop on the next start.

## Configure the server

All settings are listed in [docs/CONFIG.md](docs/CONFIG.md); they can be set in `server.properties`, as environment variables (Docker, panels) or as `--options`. The ones most hosts change:

```properties
MOON_SERVER_NAME=My Moon Sweepers server
MOON_SERVER_PASSWORD=change-me          # empty = anyone with the address can join
MOON_ALLOWED_STEAM_IDS=                 # optional SteamID64 allow-list
MOON_MAX_PLAYERS=8
MOON_AUTOSAVE_MINUTES=10
# New world (only used when the save slot is empty):
MOON_WORLD_MODE=grind                   # normal | grind | creative
MOON_WORLD_SIZE=medium                  # small | medium | large
MOON_WORLD_DIFFICULTY=standard          # standard | relaxed | challenging
MOON_WORLD_NAME=Dedicated server
```

**Choosing the rules of the world.** Game 1.1 asks for a play mode when a world is created, and the choice is stored with the world (`world.json`). The server does the same thing as the main menu (`MoonSaveSlots.TryCreate`) the first time it starts on an empty slot:

| `MOON_WORLD_MODE` | In-game description | What players see |
|---|---|---|
| `normal` | "Best for new players. No research required." | every tool is sold on the supply wall |
| `grind` | "A longer, tougher game. Equipment requires lab research." | tools are hidden/locked until researched in the lab |
| `creative` | "Build freely with the full catalogue." | full catalogue |

To change the rules of an existing world, stop the server, move its slot folder (`<data>/world/MoonSessions/slot-normal-N`) away, set `MOON_WORLD_MODE` and start again: a new world is created. The game's own backups of an old world live in `<data>/world/Backups/`; if they occupy the slot the game would pick, the mod moves the new world into `MOON_SLOT` and says so in the log.

## Game 1.1 changes (from 1.0.x)

Game 1.1 (Unity 6000.6.0f1, IL2CPP metadata v108; 1.1.2 is current) is a large update. Comparing the decompiled game code of 1.0.6 and 1.1.1:

| | 1.0.6 | 1.1.1 |
|---|---|---|
| Game classes (`Assembly-CSharp`) | 377 | 550 |
| Crew network message kinds | 79 | 117 (the 79 old ones keep their numbers) |
| World rules | one progression: buy tools on the supply wall | play modes Normal / Grind / Creative (plus Legacy for 1.0 worlds), stored per world in `world.json` |
| World folders | `MoonSessions/slot-N` | `MoonSessions/slot-normal-N`, `slot-creative-N`; 1.0 worlds stay in `slot-N` as **Legacy** |
| Save location | `Application.persistentDataPath` | cached early by `MoonDataMove` (before plugins load) |

New gameplay systems in 1.1, each with host-authoritative crew messages: inventory/packs (`Pack`), research tree and labs (`Research`, `ResearchAsk`), host decisions and custody (`Decision`, `Grant`, `Custody`, `Stock`), dust capsules that can be carried, thrown, caught and delivered, machines, sorters, storage silos, electricity, conveyors and freight, recovery boxes, team milestones, an in-game crew password.

What this release changes in the mod for 1.1:

* **Hooks moved to the new game code**: `MoonSteamLobby.Create` (now takes a password), `InviteFriends` (now takes a privacy), `MoonWorld.JoinsStraight` (7 arguments), and the dust page repair hook moved from the removed `CleanDownTo` to `InstallHostDust`, the game's new host dust page path (`ApplyCrewDustPage` → `TickDust` → `StepCrewDust` → `InstallHostDust` → `FinishCleaning` → `PolishDust`).
* **World storage**: `MoonDataMove`'s cached folder is redirected too, so the server's world stays in `<data>/world`; world folders are `slot-normal-N` / `slot-creative-N`.
* **World creation**: new worlds are created with the game's own `MoonSaveSlots.TryCreate` and `MoonSaveSlots.Mode`, using `MOON_WORLD_*`. Before this, the server loaded an empty slot directly and the game created a world **without** `world.json`, played with Legacy (1.0) rules: open supply wall, no research tree, no milestones.
* **Linux manager**: Windows paths reported by the mod under Wine (`\\?\Z:\...`) are translated, so backups work.

Known gaps (being worked on): the new 1.1 systems run in the real game on the host, but the headless server has no local player and the mod short-circuits some local-player code; capsule throwing and other new interactions still need multi-player testing. `MOON_TRACE_CREW=1` logs the host's decisions for these systems. A world created by an earlier server build (no `world.json`) keeps Legacy rules; the server logs a warning for it.

## Saves, backups and upgrades

* Worlds live under **`<MOON_DATA_DIR>/world/MoonSessions/slot-normal-N`**. Each instance owns its data folder. Never run two writers against the same world.
* Type `save` for a world save, `backup` for a save followed by a snapshot backup, or `stop` for a graceful shutdown. Wait for `SAVED`, `BACKUP` or `STOPPED` as appropriate. A queued command alone does not confirm success.
* Before upgrading, stop the server cleanly and retain an off-machine backup. Replace release binaries and the DLL while the processes are closed. Keep `server/` and your configuration intact.
* Restore only while stopped: `moon-ds restore "backup.zip" --config "server/server.properties"`. Restore preserves the previous world in a uniquely named recovery folder.
* Game 1.1 names world folders per play mode; the server plays **Normal** worlds in `slot-normal-N`. Worlds from a 1.0.x server (`slot-N`) are not picked up automatically: back them up first. The game's own 1.1 legacy import (Legacy → Normal clone) has not been tested with the dedicated server.
* Releases before 0.1.2 used the normal Unity save root. New versions do not automatically copy or overwrite that old world. Back it up and restore it deliberately into the new server's configuration.

## Troubleshooting and validation

For the cleaning/saving investigation and the exact local tests performed for 0.1.6, see [the cleaning and persistence audit](docs/AUDIT-CLEANING-2026-11-14.md). Use matching updated client/server files. Old test marks that were already changed by a previous build remain changed in that save; evaluate new strokes on untouched ground.

* **No JOIN SERVER:** check `BepInEx/LogOutput.log`, verify game version 1.1.2 and ensure one `MoonDedicated.dll` is installed under `plugins` and the included patcher under `patchers/MoonSweepers.ModEngine`.
* **Server unreachable:** wait for READY, refresh the entry, and check the **query** port, host address and firewall/NAT settings. Use `127.0.0.1` only on the host PC.
* **Join rejected:** match game/client/server versions and required mods; verify the password and allow-list. Keep Steam online. See the server console and `BepInEx/moon-ds/server.log` for admission details.
* **Save/backup failure:** retain logs and existing backups. The manager reports failures and exits nonzero after an unconfirmed final save; do not treat that shutdown as a successful backup.
* **Loader warnings about Class::Init or Unity module preloading:** install all three DLLs from the complete release and restart. The compatibility patcher uses Unity's exported metadata API and repairs malformed generated nested-type metadata before loading. Originals remain beside the affected interop DLLs as `.before-moon-repair-<hash>`. Warning/error logging stays enabled. See [loader compatibility details](docs/LOADER-COMPATIBILITY.md).

Windows local hosting, Steam authentication, world download and isolated storage have been exercised. Linux compilation and automated manager/protocol regressions are checked. On game 1.1.2 the Linux/Wine runtime has been exercised in Docker (local and on a VPS): startup to READY, external query, one player joining from a Proton client, autosave on leave, console `save`, and graceful stop with backup. AMP deployment, multiple simultaneous players and long-running vehicle/desync behavior still need acceptance testing. The embedded browser supports mouse and keyboard text entry; controller navigation is not implemented.

## Development and automatic releases

Build with a current Rust toolchain and the .NET SDK. Packaging also needs Python 3.11 or newer:

```powershell
dotnet restore mod/MoonDedicated --locked-mode
dotnet build -c Release mod/MoonDedicated --no-restore
cargo build --release --locked
.\scripts\package.ps1
```

Every push to **main** runs the release workflow. It stamps one unique numeric version into the client and both server builds, runs checks, then publishes all packages and checksums together as a GitHub Release. Failed builds publish no release. No manual tag or personal access token is needed for the normal workflow. See [release setup, numbering and first-push instructions](docs/RELEASES.md).

Licence: [GPL-3.0](LICENSE.md). Acknowledgments: [CREDITS.md](CREDITS.md).
