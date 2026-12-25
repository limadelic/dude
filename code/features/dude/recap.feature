Feature: Local after a compaction

  @roster:stops
  Scenario: After a compaction a dude gets only its local line
    * > dude local <<< '{"session_id":"sid-dune-sage","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | Your local: | dune/.claude/silos/sage/CLAUDE.local.md |
    * the output is one line
    * > dude local <<< '{"session_id":"sid-dune-sage","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'

  @roster:stops
  Scenario: A prompt gets a dude its local line
    * > dude local <<< '{"session_id":"sid-dune-sage","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"UserPromptSubmit"}'
      | Your local: | dune/.claude/silos/sage/CLAUDE.local.md |
    * the output is one line
    * > dude local <<< '{"session_id":"sid-dune-sage","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"UserPromptSubmit"}'

  @roster:stops
  Scenario: After a compaction a fork gets only its parent's local line
    * > dude recap <<< '{"session_id":"sid-dune-sage-ember","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'
      | Your local: | dune/.claude/silos/sage/CLAUDE.local.md |
    * the output is one line
    * > dude recap <<< '{"session_id":"sid-dune-sage-ember","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"SessionStart","source":"compact"}'

  @roster:stops
  Scenario: Before a compaction a dude gets the summary instructions
    * > dude local <<< '{"session_id":"sid-dune-sage","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"PreCompact"}'
      | The local at | dune/.claude/silos/sage/CLAUDE.local.md holds all state |
    * the output is one line
    * > dude local <<< '{"session_id":"sid-dune-sage","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"PreCompact"}'

  @roster:stops
  Scenario: A compaction adds the new words to the New section and keeps the old lines
    * the local "$HOME/dune/.claude/silos/sage/CLAUDE.local.md" holds:
      """
      ## Locals
      - sage: x

      ## Riley
      - riley: keep it

      ## Todo
      - todo: one

      ## Rules
      - rule: two
      """
    * the human typed these words in the transcript:
      | sale at nune |
      | tide at noon |
    * > dude recap <<< '{"session_id":"sid-dune-sage","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"PreCompact","transcript_path":"'$HOME'/transcript.jsonl"}'
    * the local "$HOME/dune/.claude/silos/sage/CLAUDE.local.md" is:
      """
      ## Locals
      - sage: x

      ## Riley
      - riley: keep it

      ## Todo
      - todo: one

      ## Rules
      - rule: two

      ## New

      - sale at nune
      - tide at noon
      """
    * > dude recap <<< '{"session_id":"sid-dune-sage","cwd":"'$HOME/dune/.claude/silos/sage'","hook_event_name":"PreCompact","transcript_path":"'$HOME'/transcript.jsonl"}'
    * the local "$HOME/dune/.claude/silos/sage/CLAUDE.local.md" is:
      """
      ## Locals
      - sage: x

      ## Riley
      - riley: keep it

      ## Todo
      - todo: one

      ## Rules
      - rule: two

      ## New

      - sale at nune
      - tide at noon
      """
    * no claude was run
