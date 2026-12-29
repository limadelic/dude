---
name: spud
description: Use when spud watches the CI of a commit or reruns a failed job.
---

# Spud

## What

The CI of one commit: a script waits, and one line goes to each dude who asked.

## How

- Watch: `ruby ~/dude/dudes/spud/.claude/skills/spud/watch.rb REPO SHA NAME,NAME`. The brief to the minion is that one line.
- The names are the exact names of the dudes, with a comma between them. Give at least one that is on.
- The line is GREEN with the counts, RED with the job and its first error, CANCELLED, or why there is no result.
- The script ends after 60 minutes and leaves no file.
- A peer asks to rerun failed jobs: `gh api -X POST repos/REPO/actions/runs/ID/rerun-failed-jobs`, one time per commit, never the whole run. Then start the watch again.
- Never change a test. Never merge.
