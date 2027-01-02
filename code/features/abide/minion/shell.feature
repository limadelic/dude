Feature: A minion and its shell in the background

  @roster:stops @jobs:minion/new
  Scenario: A minion asks for a Bash in the background and is refused
    * > dude minion < ~/caller/bash_background_of_minion.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"no shell in the background for a minion: run it in the foreground, or report"}}
      """

  @roster:stops @jobs:minion/new
  Scenario: A minion asks for a Bash in the foreground
    * > dude minion < ~/caller/foreground_of_minion.json
    * > dude minion < ~/caller/bash_background_of_minion.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"no shell in the background for a minion: run it in the foreground, or report"}}
      """

  @roster:stops
  Scenario: A minion in bypass mode gets its Bash wrapped with the time left
    * > dude minion < ~/caller/bypass_foreground_of_minion.json
      | {"hookSpecificOutput":{"hookEventName":"PreToolUse","updatedInput":{"command":                                         |
      | "trap 'echo \"time is up for this command, take a smaller one\" >&2; exit 143' TERM\\n(                               |
      | minion timer 119 $$ >/dev/null 2>&1 &)\\nls","run_in_background":false}}}                                               |
