#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

command -v chatoverflow >/dev/null || bun add -g chatoverflow
[ -e "$HOME/.config/chatoverflow/config.json" ] || chatoverflow install

command -v rust-anything >/dev/null || bun add -g rust-anything
