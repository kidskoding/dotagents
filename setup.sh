#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/install"
steps=("$@")
[ $# -gt 0 ] || steps=(claude rules grok plugins skills spartan tools mcp)

for step in "${steps[@]}"; do
  echo "==> $step"
  bash "$step.sh"
done
