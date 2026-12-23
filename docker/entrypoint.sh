#!/bin/sh
# moon-ds container entrypoint. On first run it downloads SteamCMD, asks for a
# Steam account that owns Moon Sweepers, downloads the game, installs BepInEx
# and the server mod, then serves. Settings come from MOON_* environment
# variables (see server.properties.example); an optional
# /srv/moon/data/server.properties is used too.
set -e

GAME_DIR="${MOON_GAME_DIR:-/srv/moon/game}"
DATA_DIR="${MOON_DATA_DIR:-/srv/moon/data}"
REDIST_DIR="${MOON_STEAM_REDIST_DIR:-/opt/moon/redist}"
STEAMCMD_DIR="${MOON_STEAMCMD_DIR:-$DATA_DIR/steamcmd}"
BEPINEX_URL="${MOON_BEPINEX_URL:-https://builds.bepinex.dev/projects/bepinex_be/794/BepInEx-Unity.IL2CPP-win-x64-6.0.0-be.794%2B54792c7.zip}"
APP_ID=5335510

say() { printf '[entrypoint] %s\n' "$*" >&2; }

ensure_steamcmd() {
    [ -x "$STEAMCMD_DIR/steamcmd.sh" ] && return 0
    say "descargando SteamCMD en $STEAMCMD_DIR ..."
    mkdir -p "$STEAMCMD_DIR"
    curl --retry 3 -fsSL https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz \
        | tar -xz -C "$STEAMCMD_DIR"
    chmod 755 "$STEAMCMD_DIR/steamcmd.sh"
}

download_game() {
    ensure_steamcmd
    mkdir -p "$GAME_DIR" "$DATA_DIR/home"
    if [ -z "${STEAM_USER:-}" ] && [ -f "$DATA_DIR/steam_user" ]; then
        STEAM_USER="$(cat "$DATA_DIR/steam_user")"
    fi
    if [ -z "${STEAM_USER:-}" ]; then
        if [ ! -t 0 ]; then
            say "falta STEAM_USER y no hay terminal interactiva. Corre 'docker compose up' (o 'podman compose up') en primer plano la primera vez."
            exit 2
        fi
        printf 'Cuenta de Steam con Moon Sweepers: ' >&2
        IFS= read -r STEAM_USER
    fi
    [ -n "$STEAM_USER" ] || { say "cuenta de Steam vacia"; exit 2; }
    printf '%s\n' "$STEAM_USER" > "$DATA_DIR/steam_user"
    say "SteamCMD: inicia sesion como $STEAM_USER (pedira contrasena y Steam Guard si hace falta)"
    HOME="$DATA_DIR/home" "$STEAMCMD_DIR/steamcmd.sh" \
        +@sSteamCmdForcePlatformType windows \
        +force_install_dir "$GAME_DIR" \
        +login "$STEAM_USER" \
        +app_info_update 1 \
        +app_update "$APP_ID" validate +quit
    [ -f "$GAME_DIR/MoonSweepers.exe" ] || {
        say "SteamCMD no descargo MoonSweepers.exe; revisa la cuenta y el acceso al juego"
        exit 1
    }
}

ensure_bepinex() {
    [ -d "$GAME_DIR/BepInEx/core" ] && return 0
    say "descargando BepInEx 6 IL2CPP (be.794) ..."
    tmp="$DATA_DIR/bepinex.zip"
    curl --retry 3 -fsSL "$BEPINEX_URL" -o "$tmp"
    unzip -q -o "$tmp" -d "$GAME_DIR"
    rm -f "$tmp"
}

bootstrap_game() {
    if [ "${MOON_UPDATE_GAME:-0}" = "1" ] || [ ! -f "$GAME_DIR/MoonSweepers.exe" ]; then
        download_game
    fi
    ensure_bepinex
}

cmd="${1:-serve}"
shift 2>/dev/null || true

case "$cmd" in
    bootstrap)
        bootstrap_game
        /opt/moon/moon-ds prepare --game-dir "$GAME_DIR" --data-dir "$DATA_DIR" --steam-redist-dir "$REDIST_DIR"
        ;;
    serve|check)
        bootstrap_game
        /opt/moon/moon-ds prepare --game-dir "$GAME_DIR" --data-dir "$DATA_DIR" --steam-redist-dir "$REDIST_DIR"
        if [ -f "$DATA_DIR/server.properties" ]; then
            exec /opt/moon/moon-ds "$cmd" --game-dir "$GAME_DIR" --data-dir "$DATA_DIR" \
                --steam-redist-dir "$REDIST_DIR" --config "$DATA_DIR/server.properties" "$@"
        fi
        exec /opt/moon/moon-ds "$cmd" --game-dir "$GAME_DIR" --data-dir "$DATA_DIR" \
            --steam-redist-dir "$REDIST_DIR" "$@"
        ;;
    *)
        exec /opt/moon/moon-ds "$cmd" "$@"
        ;;
esac
