---
name: merge-orca-worktree
description: "Merge an Orca worktree's branch straight into the default branch and push, without a PR. Use when the user says \"merge\", \"merge it\" or \"ship it to main\" while working in ~/orca/workspaces/<project>/<name>."
allowed_tools:
  - Bash
  - Read
---

# Merge an Orca worktree

The user works in Orca worktrees (`~/orca/workspaces/<project>/<name>`). "Merge" there means: put this branch into the default branch without a PR. This overrides any general rule about feature branches or protected `main`. Never merge or push before the user says so.

## Steps

1. In the worktree, commit the work and run `.claude/verify.sh` if the repo has one. Stop if it fails.
2. Run `git fetch origin`, then find the checkout that holds the default branch with `git worktree list`.
3. If that checkout has uncommitted changes, stop and tell the user.
4. In that checkout, run `git merge --ff-only origin/<default>`, then `git merge --ff-only <branch>`. If the second one refuses, rebase the worktree branch on the default branch, run the checks again and retry. If the rebase conflicts, tell the user.
5. Run `git push origin <default>`.

Open a PR instead when the user asks for one, or when they don't own the repo.

## Gotchas

- **`git checkout main` fails inside the worktree.** Git refuses a branch that is checked out elsewhere, so merge from the checkout that holds it.
- **Uncommitted changes in the main checkout belong to someone else's work.** Never stash, reset or commit them.
- **A rejected push can mean the branch is protected.** Never force-push. Open a PR and tell the user.
- **Leave the worktree and its branch in place.** The user removes them in Orca.
