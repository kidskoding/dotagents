#!/usr/bin/env bash
set -euo pipefail

DOTAGENTS_CLOUD=1 exec "$(dirname "$0")/setup.sh" claude grok plugins skills spartan tools mcp
