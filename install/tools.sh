#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

bun add -g chatoverflow@latest rust-anything@latest
[ -e "$HOME/.config/chatoverflow/config.json" ] || chatoverflow install

mkdir -p "$HOME/.local/bin"
ln -sfn "$REPO/add-skill" "$HOME/.local/bin/add-skill"
