Feature: A minion and its time

  @roster:stops @hook:old_minion @jobs:old_minion
  Scenario: A minion older than 5 minutes is stopped
    * > dude minion > ~/answer.json
    * > jq . ~/answer.json
      """
      {
        "hookSpecificOutput": {
          "hookEventName": "PreToolUse",
          "permissionDecision": "deny",
          "permissionDecisionReason": "time is up: one Read is free, then stop and report what is done and what is left. The dude sends a smaller job, never the same one"
        }
      }
      """

  @roster:stops @hook:old_minion_message @jobs:old_minion
  Scenario: A minion older than 5 minutes can send a message
    * > dude minion

  @roster:stops @hook:old_minion
  Scenario: A minion with no log can do the work
    * > dude minion

  @roster:stops @hook:old_minion @jobs:old_minion
  Scenario: The time of its dom lets the minion go on
    * > dude dom dune timeout 99999999
      | 99999999 dom dune |
    * > dude minion

  @roster:stops @hook:old_minion @jobs:old_minion
  Scenario: The time of its dude stops the minion
    * > dude dom dune timeout 99999999
      | 99999999 dom dune |
    * > dude dune.sage timeout 1
      | 1 dune.sage |
    * > dude minion
      | time is up: one Read is free, then stop and report what is done and what is left. The dude sends a smaller job, never the same one |

  @roster:stops @hook:read_old_minion @jobs:old_minion
  Scenario: A minion past its time can Read one result
    * > dude minion

  @roster:stops @hook:read_old_minion @jobs:old_minion_read
  Scenario: A minion past its time is stopped at its second Read
    * > dude minion
      | time is up: one Read is free, then stop and report what is done and what is left. The dude sends a smaller job, never the same one |
