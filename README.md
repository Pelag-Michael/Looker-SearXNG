# Looker-SearXNG

Looker-SearXNG is Vincea's packaged local search sidecar based on the official SearXNG project.

Vincea uses this sidecar through a local HTTP boundary:

```text
GET /healthz
GET /search?q=<query>&format=json
```

Vincea does not import SearXNG internal Python modules.

## Current Base

- Upstream: `https://github.com/searxng/searxng.git`
- Validated upstream commit: `70de3cc5611e69aae7d5756efffb8852c63b7e64`
- Observed upstream package version: `2026.6.7+70de3cc`
- Vincea integration date: `2026-06-06`
- Vincea validation date: `2026-06-07`

## Local Delta

Current Vincea delta:

- `patches/0001-windows-guard-valkeydb-pwd.patch`
  - Guards the Unix-only `pwd` module in `searx/valkeydb.py`.
  - Keeps native Windows sidecar startup from failing before the HTTP port opens.

## Build

From this repository root on Windows:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/build_sidecar.ps1
```

The script:

1. Fetches the pinned upstream SearXNG source.
2. Applies Vincea patches.
3. Creates a Python virtual environment.
4. Installs the patched SearXNG into that venv.
5. Writes a packaged sidecar folder to `dist/looker`.

The generated `dist/looker` folder is the folder intended to be copied into Vincea installer resources as `resources/looker`.

## Runtime

The generated runtime entrypoint is:

```powershell
dist/looker/start-looker.cmd
```

Vincea's backend detects this file under `resources/looker` and starts it as a managed sidecar. The sidecar binds to `127.0.0.1`; the default port is `8776`.

## Maintenance

Do not build production sidecars from floating upstream `HEAD`.

To update Looker-SearXNG:

1. Pick a specific upstream commit or release tag.
2. Update `SOURCE_MANIFEST.md`.
3. Re-apply or refresh Vincea patches.
4. Run `scripts/build_sidecar.ps1`.
5. Run Vincea's integration harness from the Vincea repo.
6. Update `VINCEA_INTEGRATION_STATUS.md`.

## License

SearXNG is AGPL-3.0-or-later. This repository preserves the AGPL boundary for the modified Looker-SearXNG sidecar. Vincea should keep communicating with it through local HTTP.

