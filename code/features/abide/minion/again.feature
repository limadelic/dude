Feature: A dude does not send the same job again

  @roster:stops @jobs:minion/again_stopped
  Scenario: The same job of a minion stopped for time is refused
    * > dude minion < ~/again_same.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"same job as the minion that was stopped, cut it smaller"}}
      """

  @roster:stops @jobs:minion/again_stopped
  Scenario: The same job is refused, a changed job goes through
    * > dude minion < ~/again_same.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"same job as the minion that was stopped, cut it smaller"}}
      """
    * > dude minion < ~/again_changed.json
