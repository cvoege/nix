---
name: merge-monitor
description: Shepherd the current branch's PR until it merges — approve it if needed, enable merge-when-ready, monitor it through the merge queue, and rebase/force-push to fix merge conflicts, retrying until it lands. Use when asked to merge-monitor a PR, get a PR merged, or babysit a PR through the merge queue.
---

# Merge Monitor

Get the current branch's PR merged, recovering from merge conflicts along the
way, then close the workspace.

**Requires**: GitHub CLI (`gh`) authenticated and available.

## Loop

1. **Approve** the PR if an approval is needed to meet the merge criteria. If this is my own pull request or a pull request that requires an approval from someone else, It means I have reached out for that person to approve and I'm simply waiting. Start a monitor every 20 minutes to check if that approval threshold has been reached. When it has, continue. Make a maximum of 10 attempts.
2. **Set it to merge when ready** (auto-merge / merge queue).
3. **Start a monitor** that waits until the merge has fully completed and gone
   through the queue.
   - Check the monitor command works as intended before running it (run one
     iteration by hand and confirm the output is what you expect).
   - Prefer the GitHub GraphQL API (`gh api graphql`) over `gh pr view` polling.
4. **On a merge conflict**: rebase the branch onto its base and fix any
   conflicts that are obvious. If any conflict is non-obvious, **stop and tell
   the user** so they can deal with it. Otherwise force push — you are fully
   authorized to force push this branch (use `--force-with-lease`).
5. If you encounter any other blockers, such as remaining comments on the PR that haven't been resolved, bail out and let the user deal with it.
6. Start a new monitor and repeat from step 1 until the PR is merged.

### Renovate PRs

If this is a Renovate PR with merge conflicts you can't fix, start a separate
monitor that waits for Renovate to rebuild the branch, then approve it yourself,
set it to merge when ready again, and continue the loop.

## Limits

- Make at most **10** attempts through the loop, then bail out and hand it to
  the user.
- Stop and tell the user if anything seems wrong (unexpected CI failures,
  review changes requested, the PR closed, permissions errors, etc.).

## Finish

Once the PR has merged, run `cw close` to exit this workspace. This skill is
the explicit request the `cw` skill requires before running `cw close`.
