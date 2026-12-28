Feature: Who a dude can send a message to

  @roster:talk @hook:talk_stranger
  Scenario: A dude that is not the from of the receiver is refused
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"failed: only dew talks to sage, send it to dew"}}
      """

  @roster:talk @hook:talk_from
  Scenario: The from of the receiver can send a message
    * > dude minion

  @roster:talk @hook:talk_no_labels
  Scenario: A message with no labels is refused to a role that needs them
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"failed: reed only does charts, with target:, steps: and expected:"}}
      """

  @roster:talk @hook:talk_sub
  Scenario: A minion with no labels is refused to a role that needs them
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"failed: reed only does charts, with target:, steps: and expected:"}}
      """
