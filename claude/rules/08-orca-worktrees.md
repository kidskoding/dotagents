## Merging Orca worktrees directly

I work in Orca worktrees (`~/orca/workspaces/<project>/<name>`). When I say "merge" in one, merge its branch straight into the default branch, without a PR. This overrides the Spartan branching rules. Never merge or push before I say so.

1. In the worktree, commit the work and run `.claude/verify.sh` if the repo has one. Stop if it fails.
2. Run `git fetch origin`. Find the checkout that holds the default branch with `git worktree list`: git refuses to check out a branch that is already checked out elsewhere, so merge from there.
3. If that checkout has uncommitted changes, stop and tell me. Never stash, reset or commit them.
4. In that checkout, run `git merge --ff-only origin/<default>`, then `git merge --ff-only <branch>`. If the second one refuses, rebase the worktree branch on the default branch, run the checks again and retry. If the rebase conflicts, tell me.
5. Run `git push origin <default>`. Never force-push. If the push is rejected because the branch is protected, open a PR instead and tell me.

Open a PR instead when I ask for one, or when I don't own the repo. Leave the worktree and its branch in place: I remove them in Orca.
