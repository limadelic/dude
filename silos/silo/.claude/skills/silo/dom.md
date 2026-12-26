# Dom

## What

A dom is one domain of the human's work: one folder, its own silos. Doms: see `~/.claude/silos/silo/.claude/skills/silo/dom.local.md`.

## How

- `~/dude` is a symlink to `~/.claude`. `~/dude`, `~/.claude` and `~/dom/dude  🎳` are one folder, one dom, one group.
- Resolve each path with realpath before you call two paths different
- A dom stays at its real path, never move it to get a short name
- A dom has two links: `~/<dom>` to the real path, and the label `~/<dom><emoji>` to `~/<dom>`, like `~/dom/dude  🎳 → ~/dude`
- Every dom uses the label in `~/dom`: the labels are in `~/.claude/silos/silo/.claude/skills/silo/dom.local.md`.
- A dom silo's state.json cwd and originCwd follow [move.md](move.md) line 14
- The label in state.json cwd is the silo's dom, the roster follows it, never move a silo to match the roster
- Only the cwd knows the label, every flag, add-dir and ref uses `~/<dom>`
- A nested dom inherits every parent CLAUDE.md, a move cuts that off
- Shared rules come by an explicit `@` import, knowledge comes by a message to the dom's silo

## Order

- `claude agents` sorts each dom group by the number in `~/.claude/jobs/<job>/order`, smaller first
- The group is every job whose cwd is the dom label or a path under it
- After a create, fork, move, rename or dup in a dom, run `dude dom <dom> sort`
