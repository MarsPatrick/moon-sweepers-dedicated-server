# Moon Sweepers Dedicated Server — 0.2.0

Release del fork (`main-1.1`) para **Moon Sweepers 1.1.2**.

## Versión del juego soportada

**1.1.2** (Unity 6000.6.0f1, Steam app 5335510, build 27596448, change 42557707, 2026-12-22).
Cliente y servidor deben estar en la misma versión: `Cfg.GameVersion` y `SUPPORTED_GAME` son
exactos; si difieren, el servidor no engancha hooks (`Game.cs`: *Unsupported running game version*)
y cliente/servidor se rechazan entre sí (`DedicatedServer.cs`: `req.GameVersion`).

## Qué cambió respecto a 0.1.x

- **Soporte 1.1.1 → 1.1.2**: `GameVersion`/`SUPPORTED_GAME` y la versión reportada por A2S
  (`src/a2s.rs`) actualizados a 1.1.2. Hooks y rutas de guardado verificados contra el juego real
  (ver «Comprobaciones»).
- **Dockerfile**: el *redist* de Steamworks (app 1007: `steamclient64.dll`, `tier0_s64.dll`,
  `vstdlib_s64.dll`) se copia desde `docker/redist/` en vez de descargarse dentro del contenedor de
  build (el DNS del builder no resuelve los CDN de Steam). Build reproducible sin red de Steam.
- **Versión base** del release: `0.2.0` (`Cargo.toml`, `.csproj`, `BuildVersion.cs`) para no colisionar
  con los *run numbers* del repositorio original.

## Hooks que cambiaron en 1.1.2

_Completar tras el diff de API (`reports/api-diff-*.txt`). La validación `MOON_VALIDATE_ONLY=1`
confirma que cada método enganchado existe y tiene el mismo número de argumentos (no sus tipos —
problema P2). Ver tabla en `reports/sync-1.1.2.md`._

## Sincronización (S1–S12)

Análisis a fondo en `reports/sync-1.1.2.md`: S1–S12 verificados contra el código 1.1.2
(**evidencia de código verificada, ejecución no verificada** — el CI no ejecuta el juego).
**No se cambió comportamiento sin prueba** (§12): los hallazgos son riesgos de mantenimiento,
ninguna corrección de sync entra en esta release salvo la que Justifique una prueba.

## Problemas conocidos (sin verificar)

- **Patcher Nexus «MoonSweepers BepInEx Patcher» (mods/9)**: no se obtuvo en este entorno
  (Nexus detrás de Cloudflare, API con auth, caja de juego `192.168.1.3` caída). La validación usa
  BepInEx 6 IL2CPP bleeding-edge + `MoonLoaderCompatibility.dll`. Si el juego real necesita el
  patcher de Nexus para generar interop, marcar como *no verificado*.
- Autor sin verificar: traspaso de vehículos al salir, comportamiento de Joonas, varios jugadores a
  la vez, desincronización en partidas largas (§12.4).
- Mundos 1.0 (`slot-N`) no se cargan solos; hay que moverlos a `slot-normal-N`.

## Actualización

1. **Respaldo** del mundo: `podman exec moon-ds /opt/moon/moon-ds send backup` (o `send save`).
2. Copiar `game/prepared/` al servidor, reconstruir la imagen, actualizar las DLL de los clientes
   (`podman cp`) y reiniciar el servicio.
3. Cliente y servidor **deben actualizarse a la vez** (misma versión de juego + DLL del release).
4. Carpetas de mundo: `slot-normal-N` / `slot-creative-N` (no `slot-N`).

## Sumas SHA-256

Los cinco archivos del release: `moon-client.zip`, `MoonDedicated.dll`,
`MoonLoaderCompatibility.dll`, `moon-ds-windows-x86_64.zip`, `moon-ds-linux-x86_64.zip`.

| Archivo | SHA-256 |
|---|---|
| `MoonDedicated.dll` | `130a91b23fc1bf3955f263eeb373fee8312419a14723f938384420fbd17aee28` |
| `MoonLoaderCompatibility.dll` | `1c40163a4cc1d28927694d33faf550fc5b117f0844a3ed17740774fc17c52fb4` |
| `moon-client.zip` | _CI_ |
| `moon-ds-windows-x86_64.zip` | _CI_ |
| `moon-ds-linux-x86_64.zip` | `20851944c70fbd81c0dbb1fb3d544bbfb467cca0a81814b04229dadacc202644` (binario Linux local; el zip CI lo recomprime) |

_El workflow calcula la versión como `0.2.0` (base) + `run_number`. Verificar reproducibilidad de la
DLL comparando el SHA local con el del release (§13.1)._

## Comprobaciones

- `checks/test_release.py` ✓ · `cargo fmt --check` ✓ · `cargo clippy --locked --all-targets -- -D warnings` ✓
- `cargo test --locked` ✓ (11/11) · `cargo build --release --locked` ✓
- `dotnet build -c Release` de `MoonDedicated` y `MoonLoaderCompatibility` ✓ (0 errores)
- `docker build` ✓ (`moon-ds:latest`) · validación `MOON_VALIDATE_ONLY=1` con el juego real: ver
  `reports/validate-27596448.log`.