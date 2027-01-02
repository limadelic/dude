Feature: A minion and its time

  @roster:stops @jobs:minion/old_minion
  Scenario: A minion older than 5 minutes is stopped
    * > dude minion < ~/caller/old_minion.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"time is up: one Read is free, then stop and report what is done and what is left. The dude sends a smaller job, never the same one"}}
      """

  @roster:stops @jobs:minion/old_minion
  Scenario: A minion older than 5 minutes can send a message
    * > dude minion < ~/caller/old_minion_message.json
    * > dude minion < ~/caller/old_minion.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"time is up: one Read is free, then stop and report what is done and what is left. The dude sends a smaller job, never the same one"}}
      """

  @roster:stops @jobs:minion/old_minion
  Scenario: A minion with no log can do the work
    * > dude minion < ~/caller/minion_no_log.json
    * > dude minion < ~/caller/old_minion.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"time is up: one Read is free, then stop and report what is done and what is left. The dude sends a smaller job, never the same one"}}
      """

  @roster:stops @jobs:minion/old_minion
  Scenario: The time of its dom lets the minion go on
    * > dude minion < ~/caller/old_minion.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"time is up: one Read is free, then stop and report what is done and what is left. The dude sends a smaller job, never the same one"}}
      """
    * > dude dom dune timeout 99999999
      | 99999999 dom dune |
    * > dude minion < ~/caller/old_minion.json

  @roster:stops @jobs:minion/old_minion
  Scenario: The time of its dude stops the minion
    * > dude dom dune timeout 99999999
      | 99999999 dom dune |
    * > dude dune.sage timeout 1
      | 1 dune.sage |
    * > dude minion < ~/caller/old_minion.json
      | time is up: one Read is free, then stop and report what is done and what is |
      | left. The dude sends a smaller job, never the same one |

  @roster:stops @jobs:minion/old_minion
  Scenario: A minion past its time can Read one result
    * > dude minion < ~/caller/read_old_minion.json
    * > dude minion < ~/caller/old_minion.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"time is up: one Read is free, then stop and report what is done and what is left. The dude sends a smaller job, never the same one"}}
      """

  @roster:stops @jobs:minion/old_minion_read
  Scenario: A minion past its time is stopped at its second Read
    * > dude minion < ~/caller/read_old_minion.json
      | time is up: one Read is free, then stop and report what is done and what is |
      | left. The dude sends a smaller job, never the same one |
