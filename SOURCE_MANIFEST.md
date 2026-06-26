# Source Manifest

## Upstream Source

- Project: SearXNG
- Repository: `https://github.com/searxng/searxng.git`
- Commit used for current Vincea validation: `70de3cc5611e69aae7d5756efffb8852c63b7e64`
- Branch observed during validation: `master`
- Package version observed during validation: `2026.6.7+70de3cc`

## Vincea Source Layout

This repository intentionally keeps the modified sidecar source separate from the proprietary Vincea application source.

The build scripts fetch upstream SearXNG at the pinned commit, apply patches from `patches/`, and build a local sidecar runtime folder.

## Current Patch Set

- `patches/0001-windows-guard-valkeydb-pwd.patch`

## Reproducibility

To reproduce the currently validated source tree:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/prepare_source.ps1
```

Output:

```text
build/source/searxng
```

That folder contains upstream SearXNG at the pinned commit with Vincea patches applied.

## Vendored snapshot (AGPL Corresponding Source)

A full in-repo snapshot of the patched source we ship lives in `vendor/searxng/`
(see `vendor/README.md`). It is the pinned commit above with the patch set
already applied. This guarantees AGPL-3.0 Corresponding Source remains available
even if the upstream commit is later removed; it does not depend on upstream
staying reachable.

