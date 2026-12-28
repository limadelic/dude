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
      | time is up: stop now, report what is done and what is left. Tell the dude: BABY STEPS, cut the job smaller and send a new minion |
