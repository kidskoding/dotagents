#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

mkdir -p "$HOME/.grok"
python3 - "$REPO/grok/config.toml" "$HOME/.grok/config.toml" <<'PY'
import sys
import tomllib
from pathlib import Path

src, dest = Path(sys.argv[1]), Path(sys.argv[2])
base = tomllib.loads(src.read_text())
cur = tomllib.loads(dest.read_text()) if dest.exists() and dest.stat().st_size else {}

def merge(dst, overlay):
    for key, value in overlay.items():
        if isinstance(value, dict) and isinstance(dst.get(key), dict):
            merge(dst[key], value)
        else:
            dst[key] = value
    return dst

def emit(value):
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, int) and not isinstance(value, bool):
        return str(value)
    if isinstance(value, float):
        return repr(value)
    if isinstance(value, str):
        return '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'
    raise TypeError(f"unsupported TOML value: {value!r}")

def dump(data, prefix=""):
    lines = []
    tables = []
    for key, value in data.items():
        if isinstance(value, dict):
            tables.append((key, value))
        else:
            lines.append(f"{key} = {emit(value)}")
    chunks = []
    if prefix and lines:
        chunks.append(f"[{prefix}]")
    chunks.extend(lines)
    body = "\n".join(chunks).rstrip()
    parts = [body] if body else []
    for key, value in tables:
        name = f"{prefix}.{key}" if prefix else key
        parts.append(dump(value, name))
    return "\n\n".join(part for part in parts if part)

dest.write_text(dump(merge(cur, base)) + "\n")
PY
