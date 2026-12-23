# Moon Sweepers dedicated server: moon-ds + Wine + Xvfb (no GPU, no Steam client).
# Build from the repository root:  docker build -f docker/Dockerfile -t moon-ds .
# On first start the entrypoint downloads SteamCMD, asks for a Steam account with
# the game, downloads Moon Sweepers (app 5335510), installs BepInEx 6 IL2CPP and
# the mod into the game volume, and then serves.

# ---------- 1. mod DLLs (MoonDedicated + MoonLoaderCompatibility)
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS mod
ENV DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
WORKDIR /src
COPY mod/ mod/
RUN dotnet restore mod/MoonDedicated --locked-mode \
 && dotnet build -c Release mod/MoonDedicated --no-restore -m:1 \
 && dotnet restore mod/MoonLoaderCompatibility --locked-mode \
 && dotnet build -c Release mod/MoonLoaderCompatibility --no-restore -m:1 \
 && ls -la mod/MoonDedicated.dll mod/MoonLoaderCompatibility.dll

# ---------- 2. moon-ds manager (Rust)
FROM rust:1-bookworm AS manager
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY src/ src/
RUN cargo build --release --locked --bin moon-ds -j 2 && strip target/release/moon-ds

# ---------- 3. runtime
# Steamworks redist (app 1007) is committed under docker/redist/ and COPY'd
# instead of downloaded here: the build container's DNS cannot resolve Steam
# CDN hostnames (steampipe.steamcontent.com, cm0.steam.valve.com) -> "no name
# available" (38). Downloaded once on the host with SteamCMD.
FROM debian:trixie-slim
RUN dpkg --add-architecture i386 \
 && apt-get update \
 && apt-get install -y --no-install-recommends \
      wine wine64 xvfb xauth ca-certificates tini procps curl unzip \
      libc6:i386 libstdc++6:i386 libgcc-s1:i386 \
 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -u 1000 -s /bin/bash moon \
 && mkdir -p /srv/moon/game /srv/moon/data /opt/moon/mod /opt/moon/redist \
 && chown -R moon:moon /srv/moon
COPY --from=manager /src/target/release/moon-ds /opt/moon/moon-ds
COPY --from=mod /src/mod/MoonDedicated.dll /src/mod/MoonLoaderCompatibility.dll /opt/moon/mod/
COPY mod/MoonSweepers.ModEngine.dll /opt/moon/mod/
COPY docker/redist/steamclient64.dll docker/redist/tier0_s64.dll docker/redist/vstdlib_s64.dll /opt/moon/redist/
COPY docker/entrypoint.sh /opt/moon/entrypoint.sh
RUN chmod 755 /opt/moon/entrypoint.sh /opt/moon/moon-ds

ENV MOON_GAME_DIR=/srv/moon/game \
    MOON_DATA_DIR=/srv/moon/data \
    MOON_STEAM_REDIST_DIR=/opt/moon/redist \
    MOON_WINE=wine \
    MOON_GAME_PORT=27025 \
    MOON_QUERY_PORT=27026

USER moon
WORKDIR /srv/moon/data
VOLUME ["/srv/moon/game", "/srv/moon/data"]
EXPOSE 27025/udp 27026/udp
# tini forwards SIGTERM: moon-ds treats it as `stop` (save, backup, exit).
STOPSIGNAL SIGTERM
ENTRYPOINT ["/usr/bin/tini", "--", "/opt/moon/entrypoint.sh"]
CMD ["serve"]
