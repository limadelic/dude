Feature: Who a dude can send a message to

  @roster:talk
  Scenario: A dude that is not the from of the receiver is refused
    * > dude minion < ~/talk/talk_stranger.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"only dew talks to sage, send it to dew"}}
      """

  @roster:talk
  Scenario: The from of the receiver can send a message
    * > dude minion < ~/talk/talk_from.json
    * > dude minion < ~/talk/talk_stranger.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"only dew talks to sage, send it to dew"}}
      """

  @roster:talk
  Scenario: A message with no labels is refused to a role that needs them
    * > dude minion < ~/talk/talk_no_labels.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"reed only does charts, with target:, steps: and expected:"}}
      """

  @roster:talk
  Scenario: A minion with no labels is refused to a role that needs them
    * > dude minion < ~/talk/talk_sub.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"reed only does charts, with target:, steps: and expected:"}}
      """
