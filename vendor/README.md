# Vendored SearXNG source snapshot

`vendor/searxng/` is a full, in-repo snapshot of the exact upstream SearXNG
source we ship, **with the Vincea patch already applied**. It exists so the
AGPL-3.0 Corresponding Source for the distributed Looker sidecar stays available
even if the pinned upstream commit later disappears from GitHub.

## Provenance

- Upstream: `https://github.com/searxng/searxng.git`
- Pinned commit: `70de3cc5611e69aae7d5756efffb8852c63b7e64`
- Applied patch: `patches/0001-windows-guard-valkeydb-pwd.patch`
  (guards `searx/valkeydb.py` against the Unix-only `pwd` module — already
  applied in this snapshot)

## Path selection

This mirrors the path set in `scripts/prepare_source.ps1`. Upstream contains
template files with `:` in their names under `utils/templates/etc/` (e.g.
`searxng.conf:socket`) that are invalid on NTFS, so the snapshot checks out the
build-relevant paths only: `searx/`, `searxng_extra/`, `client/`, `setup.py`,
`requirements*.txt`, `babel.cfg`, `manage`, the SearXNG settings template,
`README.rst`, `LICENSE`, `AUTHORS.rst`, `CHANGELOG.rst`.

## Refreshing on upstream bump

When pinning a new upstream commit:

1. Re-run `scripts/prepare_source.ps1` (or the equivalent fetch) at the new ref.
2. Re-apply `patches/`.
3. Replace `vendor/searxng/` with the new patched tree.
4. Update the pinned commit here, in `NOTICE.md`, and in `SOURCE_MANIFEST.md`.
