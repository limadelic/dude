Feature: Local after a compaction

  @roster:stops
  Scenario: After a compaction a silo is told to fix its bad local
    * > dude local <<< '{"session_id":"sid-dune-sage","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | Fix your local now. | Say nothing to the human about it. |
      | Fix your local now. | cut one that is done or replaced by a newer one. |
      | Then run `eli | /dune/.claude/silos/sage/CLAUDE.local.md` until it passes. |
      | Your local: | dune/.claude/silos/sage/CLAUDE.local.md |
    * > dude local <<< '{"session_id":"sid-dune-sage","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | local/nodate |
      | exit 0 |

  @roster:stops
  Scenario: After a compaction a good local gets no fix order
    * > dude local <<< '{"session_id":"sid-reef-sage","cwd":"'$HOME/reef/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | Your local: | reef/.claude/silos/sage/CLAUDE.local.md |
    * > dude local <<< '{"session_id":"sid-reef-sage","cwd":"'$HOME/reef/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | (Fix your local now.) |
      | (local/nodate) |
      | exit 0 |

  @roster:stops
  Scenario: After a compaction a fork is not told to fix the local of its parent
    * > dude local <<< '{"session_id":"sid-dune-sage-ember","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | Your local: | dune/.claude/silos/sage/CLAUDE.local.md |
    * > dude local <<< '{"session_id":"sid-dune-sage-ember","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | (Fix your local now.) |
      | local/nodate |
      | exit 0 |

  Rule: A compaction never changes the local

    @roster:compact
    Scenario: A compaction keeps a local that passes the eli check the same
      * the local "reef/.claude/silos/sage/CLAUDE.local.md" is saved
      * the model replies
        | 1 R Reef notes are the main thing now. |
        | 2 - Keep the notes short. |
        | === LOCAL === |
        | ADD tone: keep the notes short |
        | CUT - tone: plain words |
        | RILEY 1 |
      * > dude local <<< '{"session_id":"sid-reef-sage-write","cwd":"'$HOME/reef/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact","transcript_path":"'$HOME/.claude/projects/reef/sid-reef-sage-write.jsonl'"}'
        | Your local: | reef/.claude/silos/sage/CLAUDE.local.md |
      * the local "reef/.claude/silos/sage/CLAUDE.local.md" is unchanged

    @roster:compact
    Scenario: A compaction keeps a local that fails the eli check the same
      * the local "dune/.claude/silos/sage/CLAUDE.local.md" is saved
      * the model replies
        | 1 R Reef notes are the main thing now. |
        | 2 - Keep the notes short. |
        | === LOCAL === |
        | ADD tone: keep the notes short |
        | CUT - tone: plain words |
        | RILEY 1 |
      * > dude local <<< '{"session_id":"sid-dune-sage-write","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact","transcript_path":"'$HOME/.claude/projects/dune/sid-dune-sage-write.jsonl'"}'
        | Your local: | dune/.claude/silos/sage/CLAUDE.local.md |
      * the local "dune/.claude/silos/sage/CLAUDE.local.md" is unchanged

    @roster:stops
    Scenario: A compaction gives a session that borrows its don's local no fix order
      * > dude local <<< '{"session_id":"sid-bay","cwd":"'$HOME/bay'","hook_event_name":"SessionStart","source":"compact"}'
        | Your local: | bay/CLAUDE.local.md |
        | local/nodate | bay/CLAUDE.local.md |
        | (Fix your local now.) |  |
