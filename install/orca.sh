#!/usr/bin/env bash
# Usage: ./setup.sh orca          write orca/settings.json into Orca (Orca must be closed)
#        install/orca.sh save     copy Orca's current values into orca/settings.json
source "$(dirname "$0")/lib.sh"

python3 - "${1:-apply}" "$REPO/orca/settings.json" "$HOME/.config/orca" <<'PY'
import glob
import hashlib
import json
import os
import sqlite3
import sys
import time
from pathlib import Path

mode, saved, orca = sys.argv[1], Path(sys.argv[2]), Path(sys.argv[3])
if mode not in ("apply", "save"):
    sys.exit(f"unknown command: {mode} (use apply or save)")

index = orca / "orca-profile-index.json"
if not index.exists():
    sys.exit("Orca has no profile yet. Open it once, close it, then run this again.")
db = orca / "profiles" / json.loads(index.read_text())["activeProfileId"] / "profile-state.db"
if not db.exists():
    sys.exit(f"Orca database not found: {db}")

def is_open(path):
    for fd in glob.glob("/proc/[0-9]*/fd/*"):
        try:
            if os.path.samefile(fd, path):
                return True
        except OSError:
            pass
    return False

if mode == "apply" and is_open(db):
    sys.exit("Orca is running and would overwrite this. Quit it fully, then run ./setup.sh orca from another terminal.")

con = sqlite3.connect(f"file:{db}?mode={'ro' if mode == 'save' else 'rw'}", uri=True, isolation_level=None)

def load(domain):
    row = con.execute(
        "SELECT payload, content_hash FROM profile_state_documents WHERE domain = ?", (domain,)
    ).fetchone()
    # shortcut: relies on Orca's private database layout, replace when Orca ships a settings import
    if not row or hashlib.sha256(row[0].encode()).hexdigest() != row[1]:
        sys.exit(f"Orca changed how it stores '{domain}'. Nothing was written.")
    return json.loads(row[0])

wanted = json.loads(saved.read_text())

if mode == "save":
    for domain, values in wanted.items():
        current = load(domain)
        wanted[domain] = {key: current.get(key, value) for key, value in values.items()}
    saved.write_text(json.dumps(wanted, indent=2, ensure_ascii=False) + "\n")
    print(f"Saved Orca settings to {saved}")
    sys.exit()

backup = db.with_name("before-dotagents.db")
backup.unlink(missing_ok=True)
backup.touch(mode=0o600)
with sqlite3.connect(backup) as copy:
    con.backup(copy)

con.execute("BEGIN IMMEDIATE")
revision = int(con.execute("SELECT value FROM profile_state_meta WHERE key = 'revision'").fetchone()[0]) + 1
for domain, values in wanted.items():
    payload = json.dumps(load(domain) | values, separators=(",", ":"), ensure_ascii=False)
    con.execute(
        "UPDATE profile_state_documents SET payload = ?, revision = ?, updated_at = ?, content_hash = ? WHERE domain = ?",
        (payload, revision, int(time.time() * 1000), hashlib.sha256(payload.encode()).hexdigest(), domain),
    )
con.execute("UPDATE profile_state_meta SET value = ? WHERE key = 'revision'", (str(revision),))
con.execute("COMMIT")
print(f"Orca settings restored. Previous state: {backup}")
print("Open Orca, then install the theme: orca plugin install stablyai.orca-catppuccin-theme")
PY
