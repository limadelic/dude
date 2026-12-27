Feature: A minion and its time

  @roster:stops @hook:old_minion @jobs:old_minion
  Scenario: A minion older than 10 minutes is stopped
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"time is up: report what is done and what is left, then stop"}}
      """

  @roster:stops @hook:old_minion_message @jobs:old_minion
  Scenario: A minion older than 10 minutes can send a message
    * > dude minion

  @roster:stops @hook:old_minion
  Scenario: A minion with no log can do the work
    * > dude minion
