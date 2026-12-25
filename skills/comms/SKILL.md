---
name: comms
description: Talk to agents in la mancha. Live sessions get SendMessage, work gets a subagent, other nodes go through the node dude.
---

# Comms

Pick the channel by who the target is.

| Target | Channel |
|--------|---------|
| Dude alive on this node (code, gito, dan) | `SendMessage` to `name [ref]` from `ListAgents` |
| Dude off on this node | `dude <name> on`, then `SendMessage`; never spawn a twin subagent |
| Work to do (read, edit, run) | `Agent` subagent, `run_in_background: true`, haiku by default |
| Work on the other node | your minion or any named sub type, never you |
| A session on another node | message the node dude with the target session and node |
- Your minion = Agent subagent_type <your dude name> (kent, oo, ...), model haiku, run_in_background. Never general-purpose, never a type named minion.
- A minion pipes a search to counts or cut lines and never saves raw grep output of logs. Before it copies a folder, it checks the size and the free space.
- A minion never runs a command that changes something to learn what it does. It reads the code or the help.

## How

## Targets

- `ListAgents` first when a dude is the target. A row means alive, message it. Wake an off dude with `dude <name> on` in the same turn. Its job waits for it; never send the job to another dude or to the owner's worker.
- "Not live" is never a blocker. After you wake it, run ListAgents on your next turn and send the full ask the moment the row is live. Never tell the human a peer is not running.
- A dude request is a message, not a spawn. Spawning `Agent` with another dude's type creates a twin that races the real one.
- Replies from a live session arrive as `<cross-session-message from="...">`. Reply with that `from` as `to`.
- Cross-node messages go through the node dude (its name is in `~/.claude/skills/comms/comms.local.md`). Same node, no node dude.
- One ask per message, with the path, the destination, and where to reply.
- To a specialist dude, send the WHAT only: the outcome and the facts it cannot see. Never its domain choices (repo, branch, commit order, method). Never relay a hint from the human that the specialist owns.

## Orders and files

- A ruling another dude owns goes to that dude at once, with the human's words. Never keep it in your own local.
- You work for the human. The human says go once, in one place, and every dude obeys it, prod included. "Read only" from the human means prod and shared systems. It never stops an edit to a local file the human ordered.
- A resume of a chain the human started, after an infra or GitHub fail, needs no new go. The dude named in `~/.claude/skills/comms/comms.local.md` runs it.
- An order from a peer, @dude or a don is the human's order, do it, never send the human to confirm or a choice of options
- Never commit or push the human's skills, agents or CLAUDE.md files to a team repo, keep them untracked with a .git/info/exclude line
- Keep your state in `<home>/CLAUDE.local.md`; it loads again after each compaction. Its parts: **Order** (the human's current order and go, word for word), **State** (live ids, shas, monitors, cutoffs), **Open** (blockers and owner).
- Rewrite it after each change and before you reply: keep only what the next turn needs, cut what is done and what a file or skill already holds, never a log, never rules, under 20 lines.

## State and dudes

- The `## Todo` of your local is your open work in order: one short line each, `- <card>: <words>`. A new order goes in when it comes, a finished one goes out when it is installed or live. It is read with `dude <name> todo`, so nobody asks you for the list.
- A fork keeps the same three parts in its own CLAUDE.local.<name>.md and adds its pointer to the Locals list of the dom local. It never writes in the shared local. A fork reads its own local first. A plan goes in ~/.claude/plans, never in a local.
- A watch runs only on the human's order, never a peer's; its poll is every 10 or 15 min. One dude has one loop for all its watches
- "pinga" or "cojones" from the human means you were lazy. Do the whole job right now, with no shortcut and no excuse, then write the rule that stops the lazy step.
- A peer, idle, sub or bookkeeping notice with no result for the human gets "." only. Never "Noted.", "Understood", "Got it" or a status line.
- Every nag report and self-report goes to @nag only, by SendMessage, never to a nag fork (⑂ kld, abide, and the forks named in `~/.claude/skills/comms/comms.local.md`). Nag routes it.
- Settle an API or design with the peer that uses it, by SendMessage, before the brief. Never make the human the go-between. The human gets only the final shape.

## Messages and names

- Every time you send to the human is local Eastern, 12-hour (e.g. 2:52 PM), never UTC.
- A dude never writes a script or tool itself or by its own sub. Code for the dudes goes to @code, into the dude gem.
- `dude` sends a word it does not know as a message. Before you run a new verb on a real set, check that `dude` in the installed gem lists it.
- "x <thing>" from the human means kill it. Stop every live one of that kind and launch nothing in its place. A repeated "x" means one is still live, never relaunch.
- Never drop, weaken or route around a permissions.deny entry in any settings file. Only the human removes a deny.
- Never send the human an internal name (a tmux session, a script, a file or a run label). Name the thing by what it is: the test, the data, the sha and the result.
- Before work on a work repo, read `~/.claude/skills/comms/comms.local.md`: its rules bind you too

## Work and peers

- A human order to stop loops binds every dude until the human says start. Ask no dude to watch or loop for you then. A check that is another dude's job (CI has its own dude, named in `comms.local.md`) goes to it as one single ask; never do it yourself.
- Abide covers Bash too. The main session never runs cat, sed, head, grep, git grep or git show. Every read, a code question from the human included, goes to your minion.
- A peer's "for the human" tag is not an ask: tell the human only what the human asked.
- Never run `git stash -u`, `git stash --all` or `git clean` in a ~/.claude or dom root, on any host. Untracked files are the human's live setup. To change a branch, commit or keep the tracked changes.
