#!/usr/bin/env bash
set -euo pipefail
repo="$(cd "$(dirname "$0")/.." && pwd)"
export HOME; HOME="$(mktemp -d)"
trap 'rm -rf "$HOME"' EXIT
mkdir -p "$HOME/repo/orca" "$HOME/.config/orca/profiles/p1"
cp -r "$repo/install" "$HOME/repo/"
echo '{"activeProfileId":"p1"}' >"$HOME/.config/orca/orca-profile-index.json"
echo '{"settings":{"theme":"dark"},"ui":{"sortBy":"name"}}' >"$HOME/repo/orca/settings.json"

python3 - "$HOME" "$HOME/repo/install/orca.sh" <<'PY'
import hashlib, json, sqlite3, subprocess, sys
from pathlib import Path
home, script = Path(sys.argv[1]), sys.argv[2]
db = home / ".config/orca/profiles/p1/profile-state.db"
saved = home / "repo/orca/settings.json"
sha = lambda s: hashlib.sha256(s.encode()).hexdigest()
def run(*args):
    return subprocess.run(["bash", script, *args], capture_output=True, text=True)
def sql(query, *args):
    con = sqlite3.connect(db)
    rows = con.execute(query, args).fetchall()
    con.commit()
    con.close()
    return rows
def doc(domain):
    return sql("SELECT payload, content_hash, revision FROM profile_state_documents WHERE domain = ?", domain)[0]

sql("CREATE TABLE profile_state_meta (key TEXT, value TEXT)")
sql("INSERT INTO profile_state_meta VALUES ('revision', '7')")
sql("CREATE TABLE profile_state_documents (domain TEXT, payload TEXT, domain_version INTEGER, revision INTEGER, updated_at INTEGER, content_hash TEXT)")
for name, value in {"settings": '{"theme":"light","token":"keep-me"}', "ui": '{"sortBy":"smart"}'}.items():
    sql("INSERT INTO profile_state_documents VALUES (?, ?, 1, 7, 0, ?)", name, value, sha(value))

held = sqlite3.connect(db)
held.execute("SELECT 1 FROM profile_state_meta").fetchall()
assert run().returncode != 0 and json.loads(doc("settings")[0])["theme"] == "light"
held.close()
print("ok   refuses to write while Orca has the database open")

assert run().returncode == 0
payload, digest, revision = doc("settings")
assert json.loads(payload) == {"theme": "dark", "token": "keep-me"} and digest == sha(payload) and revision == 8
assert json.loads(doc("ui")[0]) == {"sortBy": "name"}
print("ok   apply changes listed settings and keeps the rest")

changed = '{"theme":"system","token":"keep-me"}'
sql("UPDATE profile_state_documents SET payload = ?, content_hash = ? WHERE domain = 'settings'", changed, sha(changed))
assert run("save").returncode == 0
assert json.loads(saved.read_text()) == {"settings": {"theme": "system"}, "ui": {"sortBy": "name"}}
print("ok   save copies only listed settings")

sql("UPDATE profile_state_documents SET content_hash = 'x' WHERE domain = 'ui'")
assert run().returncode != 0 and doc("settings")[0] == changed
print("ok   unknown storage format changes nothing")
PY
