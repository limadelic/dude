Feature: A minion and its time

  @roster:stops @hook:old_minion @jobs:old_minion
  Scenario: A minion older than 5 minutes is stopped
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"time is up: stop now, report what is done and what is left. Tell the dude: BABY STEPS, cut the job smaller and send a new minion"}}
      """

  @roster:stops @hook:old_minion_message @jobs:old_minion
  Scenario: A minion older than 5 minutes can send a message
    * > dude minion

  @roster:stops @hook:old_minion
  Scenario: A minion with no log can do the work
    * > dude minion
