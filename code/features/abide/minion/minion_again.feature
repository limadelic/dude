Feature: A dude does not send the same job again

  @roster:stops @hook:again_same @jobs:again_stopped
  Scenario: The same job of a minion stopped for time is refused
    * > dude minion > ~/answer.json
    * > jq . ~/answer.json
      """
      {
        "hookSpecificOutput": {
          "hookEventName": "PreToolUse",
          "permissionDecision": "deny",
          "permissionDecisionReason": "same job as the minion that was stopped, cut it smaller"
        }
      }
      """

  @roster:stops @hook:again_changed @jobs:again_stopped
  Scenario: A changed job goes through
    * > dude minion
