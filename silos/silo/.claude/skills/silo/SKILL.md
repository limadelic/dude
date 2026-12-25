---
name: silo
description: Use when starting, restarting or messaging a long-running specialist bg session (a dude) like code or gito.
---

# Dude
## What

One specialist, one long-running bg session, one job. The agent file is its identity, the skill file is how it works, the session context is just the daily record. @dude makes dudes and clears twins; anybody wakes one with `dude <name> on`.

## How

- Probe `claude agents --json`, a row means alive
- Alive: `SendMessage` it by its `name [ref]` from `ListAgents`, see comms skill
- One message, one intent, the answer comes back on the wire, wait for it (`notify_when_idle` once), nothing you dig up yourself is the answer
- A dude request is a message, never a new session. Off: `dude <name> on`, never launch one by hand
- A peer asks, you do it, never make the human come say it himself
- The don is the session the human puts in charge, it says so in its message, a don request is the human's request, do it and never ask the human, push back only by naming the specific rule it breaks
- Work or a blocker another dude can clear goes to that dude, never to the human, the screen and keyboard are mac's
- A blocking call passes its first test, a fast run looks the same as an async one, so grep for the wait instead of trusting a green pass
- Never edit your own skills or agent file, they are improved from outside

| Dom | Folder | Label | Dudes |
|-----|--------|-------|-------|
| dude | ~/dude → ~/.claude | ~/dom/dude  🎳 | dude, code, elle, gito, dude.aslak, dude.kent |
| elita | ~/dom/elita | ~/dom/elita  🐶 | elita, eli, elita.aslak, elita.benito, elita.kent, freeq |
| idols | ~/dom/idols | ~/dom/idols  🗿 | arana, aslak, benito, beth, dan, kano, kent, martin |
| silo | ~/dom/silo → ~/.claude/silos/silo | ~/dom/silo  👁️  | silo, nag |

The other doms are in `~/.claude/silos/silo/.claude/skills/silo/dom.local.md`

## Refs
- **Create**: See [create.md](create.md) to make a dude
- **Wake**: See [wake.md](wake.md) to wake a dude
- **Dup**: See [dup.md](dup.md) to remove a twin
- **Rename**: See [rename.md](rename.md) to rename a dude
- **Move**: See [move.md](move.md) to move a dude to a new cwd
- **Port**: See [port.md](port.md) to copy a dom to another node as native dudes
- **Dom**: See [dom.md](dom.md) for doms and their symlinks
- **Don**: See [don.md](don.md) for the don of a dom
- **Fork**: See [fork.md](fork.md) for a fork per activity
- **Minion**: See [minion.md](minion.md) for a dude's sub
- **RC**: See [rc.md](rc.md) to turn Remote Control on or off in a dude. **Engine**: See [engine.md](engine.md) to switch a dude to another engine
- **Monitor**: See [monitor.md](monitor.md) for `/silo monitor`, the twins and strays watch
- **Idol**: See [idol.md](idol.md) for a persona for a role that adapts to its dom
- **Roster**: `~/.claude/dude/roster.json` has every dom and dude, update it on create, rename, move and dup
