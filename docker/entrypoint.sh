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
BEPINEX_VERSION=be.793
BEPINEX_MARKER="$GAME_DIR/BepInEx/.moon-bepinex-version"
BEPINEX_URL="${MOON_BEPINEX_URL:-https://builds.bepinex.dev/projects/bepinex_be/793/BepInEx-Unity.IL2CPP-win-x64-6.0.0-be.793%2Bdbc82f0.zip}"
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
            say "falta STEAM_USER y no hay terminal interactiva."
            say "Primera vez: corre 'podman compose up' (o 'docker compose up') en primer plano, o defini STEAM_USER en .env"
            exit 2
        fi
        say "=== LOGIN DE STEAM (primera vez) ==="
        say "Paso 1: escribi el USUARIO de Steam (cuenta que tiene Moon Sweepers) y presiona Enter."
        say "Paso 2: SteamCMD va a pedir la CONTRASENA; escribila y presiona Enter (no se muestra en pantalla)."
        say "Paso 3: si aparece, escribi el codigo de Steam Guard y presiona Enter."
        printf 'Usuario de Steam: ' >&2
        IFS= read -r STEAM_USER
    else
        say "Usando cuenta de Steam configurada: $STEAM_USER"
    fi
    [ -n "$STEAM_USER" ] || { say "cuenta de Steam vacia"; exit 2; }
    printf '%s\n' "$STEAM_USER" > "$DATA_DIR/steam_user"
    say "=== INICIANDO SESION EN STEAMCMD ==="
    say "Si SteamCMD pide contrasena o Steam Guard, escribilo en esta terminal y presiona Enter (la contrasena no se muestra)."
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
    if [ -d "$GAME_DIR/BepInEx/core" ] && [ "$(cat "$BEPINEX_MARKER" 2>/dev/null || true)" = "$BEPINEX_VERSION" ]; then
        return 0
    fi
    if [ -d "$GAME_DIR/BepInEx" ] || [ -d "$GAME_DIR/dotnet" ]; then
        say "actualizando BepInEx existente a $BEPINEX_VERSION ..."
        rm -rf "$GAME_DIR/BepInEx" "$GAME_DIR/dotnet"
    fi
    say "descargando BepInEx 6 IL2CPP ($BEPINEX_VERSION) ..."
    tmp="$DATA_DIR/bepinex.zip"
    curl --retry 3 -fsSL "$BEPINEX_URL" -o "$tmp"
    unzip -q -o "$tmp" -d "$GAME_DIR"
    rm -f "$tmp"
    printf '%s\n' "$BEPINEX_VERSION" > "$BEPINEX_MARKER"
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
