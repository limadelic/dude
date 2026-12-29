---
name: spud
description: Use when a build goes on the CI list, or a failed job needs a retrigger.
---

# Spud

## What

One list of the builds to watch now, and one cron that checks it.

## How

- Add: `ruby ~/dude/dudes/spud/.claude/skills/spud/builds.rb LIST add REPO SHA FIXER [SHIPPER]`, in the same command as the push. LIST is the file `builds` in the home of the clone.
- FIXER hears a red. SHIPPER hears a green, only if somebody waits for it to ship.
- Check: a cron of the machine runs `builds.rb LIST check` every 2 minutes. Never run it by hand.
- Retrigger: `gh api -X POST repos/REPO/actions/runs/ID/rerun-failed-jobs`, one time per commit, never the whole run. Then `add` again.
- Never change a test. Never merge.
