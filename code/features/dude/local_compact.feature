Feature: Local after a compaction

  @roster:stops
  Scenario: After a compaction a silo gets only its local line
    * > dude local <<< '{"session_id":"sid-dune-sage","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | Your local: | dune/.claude/silos/sage/CLAUDE.local.md |
    * the output is one line
    * > dude local <<< '{"session_id":"sid-dune-sage","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | exit 0 |

  @roster:stops
  Scenario: After a compaction a good local gets only its local line
    * > dude local <<< '{"session_id":"sid-reef-sage","cwd":"'$HOME/reef/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | Your local: | reef/.claude/silos/sage/CLAUDE.local.md |
    * the output is one line
    * > dude local <<< '{"session_id":"sid-reef-sage","cwd":"'$HOME/reef/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | exit 0 |

  @roster:stops
  Scenario: After a compaction a fork gets only its parent's local line
    * > dude local <<< '{"session_id":"sid-dune-sage-ember","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | Your local: | dune/.claude/silos/sage/CLAUDE.local.md |
    * the output is one line
    * > dude local <<< '{"session_id":"sid-dune-sage-ember","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | exit 0 |

  @roster:stops
  Scenario: A compaction gives a session that borrows its don's local its line
    * > dude local <<< '{"session_id":"sid-bay","cwd":"'$HOME/bay'","hook_event_name":"SessionStart","source":"compact"}'
      | Your local: | bay/CLAUDE.local.md |
    * the output is one line

  @roster:stops
  Scenario: Before a compaction a silo gets the summary instructions
    * > dude local <<< '{"session_id":"sid-dune-sage","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"PreCompact"}'
      | The local at | dune/.claude/silos/sage/CLAUDE.local.md holds all state |
    * the output is one line
    * > dude local <<< '{"session_id":"sid-dune-sage","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"PreCompact"}'
      | exit 0 |

  @roster:stops
  Scenario: After a compaction a silo with a two-hash Locals heading gets its local line
    * > dude local <<< '{"session_id":"sid-moss-sage","cwd":"'$HOME/moss/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | Your local: | moss/.claude/silos/sage/CLAUDE.local.md |
    * the output is one line

  @roster:stops
  Scenario: After a compaction a fork under a two-hash Locals heading gets its parent's local line
    * > dude local <<< '{"session_id":"sid-moss-sage-ember","cwd":"'$HOME/moss/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | Your local: | moss/.claude/silos/sage/CLAUDE.local.md |
    * the output is one line
