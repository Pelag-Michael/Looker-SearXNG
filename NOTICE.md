# Notices

Looker-SearXNG includes and modifies SearXNG.

## SearXNG

- Upstream repository: `https://github.com/searxng/searxng`
- License: AGPL-3.0-or-later
- Upstream commit used for the current Vincea validation: `70de3cc5611e69aae7d5756efffb8852c63b7e64`

## Vincea Modifications

Current modification:

- Windows compatibility patch for `searx/valkeydb.py` so the Unix-only `pwd` module is optional.

Modified by Vincea/Ceasol for the Looker local search sidecar.

## Boundary

Vincea communicates with Looker-SearXNG through local HTTP endpoints. The Vincea application does not import SearXNG internal Python modules.

