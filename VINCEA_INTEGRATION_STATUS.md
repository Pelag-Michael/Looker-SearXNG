# Vincea Integration Status

## Current Integrated Version

This repository is the public source home for Vincea's modified `Looker-SearXNG` sidecar.

The currently integrated Vincea search layer is the 2026-06-06 integration:

- Vincea feature name: `Looker`
- Base engine: SearXNG
- Upstream source: `https://github.com/searxng/searxng.git`
- Upstream commit validated during integration: `70de3cc5611e69aae7d5756efffb8852c63b7e64`
- Upstream package version observed during validation: `2026.6.7+70de3cc`
- Vincea integration validation date: 2026-06-07
- Build/package scripts added: 2026-06-07

## Current Delta

The first Windows validation required one compatibility patch:

- Guard `searx/valkeydb.py` against the Unix-only `pwd` module.
- Skip the `pwd.getpwuid()` logging path when `pwd` is unavailable.

Vincea talks to Looker-SearXNG through the local SearXNG-compatible HTTP JSON API:

```text
GET /search?q=<query>&format=json
GET /healthz
```

Vincea does not import SearXNG internal Python modules directly.

## Repository Contents

- `patches/`: Vincea patch set applied on top of upstream SearXNG.
- `config/`: Vincea sidecar settings.
- `scripts/`: source preparation, sidecar build, and sidecar smoke-test scripts.
- `LICENSE`: AGPL-3.0-or-later license text from upstream SearXNG.
- `NOTICE.md`: attribution and modification notes.

## Maintenance Plan

Future Looker-SearXNG updates should be maintained from the official upstream SearXNG source.

Recommended process:

1. Pick and pin a specific upstream SearXNG commit or release tag.
2. Re-apply Vincea's local compatibility/config patches.
3. Run Vincea's real sidecar validation harness.
4. Update this file with the new upstream commit, validation date, and local delta.
5. Ship the matching sidecar resources with Vincea.

Production builds should not use floating upstream `HEAD`.

## License Notes

SearXNG is licensed under AGPL-3.0. This repository must preserve upstream copyright and license notices.

If Vincea ships a modified Looker-SearXNG sidecar, this repository should contain the modified source, config, and build scripts needed to satisfy the AGPL obligations for that sidecar.
