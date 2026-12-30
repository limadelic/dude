---
name: spud
description: Use when a build goes on the CI list, or a failed job needs a retrigger.
---

# Spud

## What

One list of the builds to watch now, and one cron that checks it.

## How

- Add: `ruby ~/dude/dudes/spud/.claude/skills/spud/builds.rb LIST add REPO SHA FIXER [SHIPPER]`, in the same command as the push. The home of the clone names LIST and ENGINE.
- A repo of another machine is written `ENGINE:OWNER/NAME`, the rest of the line is the same. ENGINE is the command that runs there, and the script calls it.
- FIXER hears a red. SHIPPER hears a green, only if somebody waits for it to ship.
- Check: a cron of the machine runs `builds.rb LIST check` every 2 minutes. Never run it by hand.
- Retrigger: `gh api -X POST repos/REPO/actions/runs/ID/rerun-failed-jobs`, one time per commit, never the whole run. Then `add` again.
- Retrigger on another machine: find the run with `ENGINE "gh api 'repos/OWNER/NAME/actions/runs?head_sha=SHA' --jq '.workflow_runs[]|[.id,.name,.conclusion]|@tsv'"`, then `ENGINE "gh api -X POST repos/OWNER/NAME/actions/runs/ID/rerun-failed-jobs"`, one time per commit, then `add` again. At most two ENGINE calls per minion.
- Never change a test. Never merge.
