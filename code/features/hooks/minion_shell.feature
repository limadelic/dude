Feature: A minion and its shell in the background

  @roster:stops @hook:bash_background_of_minion @jobs:new_minion
  Scenario: A minion asks for a Bash in the background and is refused
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"no shell in the background for a minion: run it in the foreground, or report"}}
      """

  @roster:stops @hook:foreground_of_minion @jobs:new_minion
  Scenario: A minion asks for a Bash in the foreground
    * > dude minion
