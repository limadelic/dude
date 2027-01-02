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
  Scenario: The dude is denied Bash, a session with no row goes on
    * > dude minion < ~/caller/bash_of_dude.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude minion < ~/caller/bash_with_no_row.json

  @roster:stops
  Scenario: Main session is denied Bash, dune.sage leaves no-row alone
    * > dude minion < ~/tool/bash.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude minion dune.sage < ~/caller/bash_with_no_row.json

  @roster:linked
  Scenario: A parked dude is denied, a folder session file goes on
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
  Scenario: Another dude is denied, dune.sage leaves it alone
    * > dude minion < ~/caller/another_dude.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude minion dune.sage < ~/caller/another_dude.json

  @roster:stops
  Scenario: The dude is denied its Bash call, dune.sage leaves a fork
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
  Scenario: Another dude is denied, the name can come before minion
    * > dude minion < ~/caller/another_dude.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude dune.sage minion < ~/caller/another_dude.json

  @roster:stops
  Scenario: The main session is denied Bash, send_message goes on
    * > dude minion < ~/tool/bash.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude minion < ~/tool/send_message.json

  @roster:linked
  Scenario: A parked dude is denied its Bash call
    * > dude minion < ~/caller/bash_of_a_parked_dude.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
