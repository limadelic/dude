# Idol

## What

- Idol: persona for a role that adapts to its dom, like kent or benito. One persona, many doms.

## How

- Persona `~/dude/silos/<idol>/CLAUDE.md`: who it is and how it thinks, same in every dom, changes almost never
- Minion `~/dude/silos/<idol>/.claude/agents/<idol>.md`
- Dom local `<dom>/.claude/silos/<idol>/CLAUDE.md`: line 1 names it `<dom>.<idol>`, line 2 `@~/dude/silos/<idol>/CLAUDE.md`, then the dom facts only
- Dom skill `<dom>/.claude/silos/<idol>/.claude/skills/<idol>/`: how it does the job in that dom, grows with use
- Launch: cwd `~/<dom>`, `--add-dir ~/dude/silos/<idol>` and `--add-dir ~/<dom>/.claude/silos/<idol>`, env `CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1` or neither loads
- A new dom gets a new dom local and dom skill, the persona does not change
- A plugin idol (persona in plugin `agents/<idol>.md`) launches with `--agent <idol>`, node facts go in the node settings env
