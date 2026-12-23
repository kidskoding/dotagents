## Giving every project a check script

A global Stop hook runs `<repo root>/.claude/verify.sh` whenever files changed, and sends Claude back if it fails. A repo without that file gets no checks.

When you change code in a repo I own that has no `.claude/verify.sh`, create it in the same piece of work, without asking:

- Use only checks the repo already has: typecheck, lint, fast tests. Take the commands from its `package.json`, `Makefile`, CI workflow or equivalent. If it has none, don't create the file.
- Start it with `set -e`, and use the repo's own package manager.
- Run each command first and include only those that pass now and finish in about 60 seconds in total. Leave out e2e tests, full builds, and anything that deploys, needs secrets, edits files or writes to a real database or service.
- Commit it with the change if you are committing anyway, and tell me in one line which checks it runs.

Skip repos I don't own (forks of and clones from other people), and read-only tasks. When you add or rename a check command in a repo that has the file, update it. Never weaken or delete a check to get past a failure: fix the cause or tell me.
