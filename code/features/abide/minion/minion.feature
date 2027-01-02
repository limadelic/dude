Feature: What the minion hook denies and allows

  @roster:stops
  Scenario Outline: The main session of a dude is denied its <tool> call
    * > dude minion < ~/<input>
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """

    Examples:
      | tool  | input           |
      | Bash  | tool/bash.json  |
      | Edit  | tool/edit.json  |
      | Write | tool/write.json |

  @roster:stops
  Scenario Outline: The main session of a dude is denied its <tool> call too
    * > dude minion < ~/<input>
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """

    Examples:
      | tool         | input                    |
      | Grep         | grep.json                |
      | Glob         | tool/glob.json           |
      | WebSearch    | tool/web_search.json     |
      | WebFetch     | tool/web_fetch.json      |
      | an MCP tool  | tool/mcp.json            |
      | NotebookEdit | notebook_edit.json       |

  @roster:stops
  Scenario: The dude itself is denied its Bash call
    * > dude minion < ~/caller/bash_of_dude.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """

  @roster:stops
  Scenario: Another dude is denied its Bash call too
    * > dude minion < ~/caller/bash_of_another_dude.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """

  @roster:stops
  Scenario: The dude is denied its Bash call, a plain claude goes on
    * > dude minion < ~/caller/bash_of_dude.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude minion < ~/caller/bash_of_plain_claude.json

  @roster:stops
  Scenario: A session that is not in the list of dudes can do the work
    * > dude minion < ~/caller/bash_of_dude.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude minion < ~/caller/bash_with_no_row.json

  @roster:stops
  Scenario: A minion for one dude leaves an unknown session alone
    * > dude minion < ~/tool/bash.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude minion dune.sage < ~/caller/bash_with_no_row.json

  @roster:linked
  Scenario: A session file that is a folder stops nothing
    * > dude minion < ~/caller/bash_of_a_parked_dude.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude minion < ~/caller/bash_with_no_row.json

  @roster:stops @jobs:minion/new
  Scenario: The main session is denied its Bash call, its sub goes on
    * > dude minion < ~/tool/bash.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude minion < ~/bash_of_a_sub.json

  @roster:stops
  Scenario: A minion for one dude leaves another dude alone
    * > dude minion < ~/caller/another_dude.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude minion dune.sage < ~/caller/another_dude.json

  @roster:stops
  Scenario: A minion for one dude leaves a fork of it alone
    * > dude minion < ~/caller/bash_of_dude.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude minion dune.sage < ~/caller/fork_of_a_dude.json

  @roster:stops
  Scenario: The name with @ can come after minion
    * > dude minion @dude < ~/caller/bash_of_dude.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """

  @roster:stops
  Scenario: The name can come before minion
    * > dude minion < ~/caller/another_dude.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude dune.sage minion < ~/caller/another_dude.json

  @roster:stops
  Scenario: Another tool of the main session can do the work
    * > dude minion < ~/tool/bash.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude minion < ~/tool/send_message.json

  @roster:linked
  Scenario: A dude that is off is denied its Bash call
    * > dude minion < ~/caller/bash_of_a_parked_dude.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
