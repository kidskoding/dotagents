#!/usr/bin/env bash
set -euo pipefail

# mcp is left out: it needs codex and CLIs that only exist on a workstation
DOTAGENTS_CLOUD=1 exec "$(dirname "$0")/setup.sh" claude plugins skills spartan tools
