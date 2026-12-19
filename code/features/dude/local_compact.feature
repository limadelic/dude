Feature: Local after a compaction

  @roster:stops
  Scenario: After a compaction a silo is told to fix its bad local
    * > dude local <<< '{"session_id":"sid-dune-sage","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | Fix your local now. | Say nothing to the human about it. |
      | Your local: | dune/.claude/silos/sage/CLAUDE.local.md |
    * > dude local <<< '{"session_id":"sid-dune-sage","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | local/cap |
      | exit 0 |

  @roster:stops
  Scenario: After a compaction a good local gets no fix order
    * > dude local <<< '{"session_id":"sid-reef-sage","cwd":"'$HOME/reef/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | Your local: | reef/.claude/silos/sage/CLAUDE.local.md |
    * > dude local <<< '{"session_id":"sid-reef-sage","cwd":"'$HOME/reef/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | (Fix your local now.) |
      | (local/cap) |
      | exit 0 |

  @roster:stops
  Scenario: After a compaction a fork is not told to fix the local of its parent
    * > dude local <<< '{"session_id":"sid-dune-sage-ember","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | Your local: | dune/.claude/silos/sage/CLAUDE.local.md |
    * > dude local <<< '{"session_id":"sid-dune-sage-ember","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | (Fix your local now.) |
      | local/cap |
      | exit 0 |
