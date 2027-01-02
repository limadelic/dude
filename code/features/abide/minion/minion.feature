Feature: What the minion hook denies and allows

  @roster:stops
  Scenario Outline: The main session of a dude is denied its <tool> call
    * > dude minion > ~/answer.json
    * > jq . ~/answer.json
      """
      {
        "hookSpecificOutput": {
          "hookEventName": "PreToolUse",
          "permissionDecision": "deny",
          "permissionDecisionReason": "send the minion"
        }
      }
      """

    @hook:bash
    Examples:
      | tool |
      | Bash |

    @hook:edit
    Examples:
      | tool |
      | Edit |

    @hook:write
    Examples:
      | tool  |
      | Write |

  @roster:stops
  Scenario Outline: The main session of a dude is denied its <tool> call too
    * > dude minion > ~/answer.json
    * > jq . ~/answer.json
      """
      {
        "hookSpecificOutput": {
          "hookEventName": "PreToolUse",
          "permissionDecision": "deny",
          "permissionDecisionReason": "send the minion"
        }
      }
      """

    @hook:grep
    Examples:
      | tool |
      | Grep |

    @hook:glob
    Examples:
      | tool |
      | Glob |

    @hook:web_search
    Examples:
      | tool      |
      | WebSearch |

    @hook:web_fetch
    Examples:
      | tool     |
      | WebFetch |

    @hook:mcp
    Examples:
      | tool        |
      | an MCP tool |

    @hook:notebook_edit
    Examples:
      | tool         |
      | NotebookEdit |

  @roster:stops @hook:bash_of_dude
  Scenario: The dude itself is denied its Bash call
    * > dude minion > ~/answer.json
    * > jq . ~/answer.json
      """
      {
        "hookSpecificOutput": {
          "hookEventName": "PreToolUse",
          "permissionDecision": "deny",
          "permissionDecisionReason": "send the minion"
        }
      }
      """

  @roster:stops @hook:bash_of_another_dude
  Scenario: Another dude is denied its Bash call too
    * > dude minion > ~/answer.json
    * > jq . ~/answer.json
      """
      {
        "hookSpecificOutput": {
          "hookEventName": "PreToolUse",
          "permissionDecision": "deny",
          "permissionDecisionReason": "send the minion"
        }
      }
      """

  @roster:stops @hook:bash_of_plain_claude
  Scenario: A plain claude session can do the work
    * > dude minion

  @roster:stops @hook:bash_with_no_row
  Scenario: A session with no row can do the work
    * > dude minion

  @roster:stops @hook:bash_with_no_row
  Scenario: A minion for one dude leaves a session with no row alone
    * > dude minion dune.sage

  @roster:linked @hook:bash_with_no_row
  Scenario: A session file that is a folder stops nothing
    * > dude minion

  @roster:stops @hook:bash_of_a_sub @jobs:new_minion
  Scenario: A sub of a dude can do the work
    * > dude minion

  @roster:stops
  Scenario Outline: A minion for one dude leaves <case> alone
    * > dude minion dune.sage

    @hook:another_dude
    Examples:
      | case         |
      | another dude |

    @hook:fork_of_a_dude
    Examples:
      | case         |
      | a fork of it |

  @roster:stops @hook:bash_of_dude
  Scenario: The name with @ can come after minion
    * > dude minion @dude > ~/answer.json
    * > jq . ~/answer.json
      """
      {
        "hookSpecificOutput": {
          "hookEventName": "PreToolUse",
          "permissionDecision": "deny",
          "permissionDecisionReason": "send the minion"
        }
      }
      """

  @roster:stops @hook:another_dude
  Scenario: The name can come before minion
    * > dude dune.sage minion

  @roster:stops @hook:send_message
  Scenario: Another tool of the main session can do the work
    * > dude minion

  @roster:linked @hook:bash_of_a_parked_dude
  Scenario: A parked dude is denied its Bash call
    * > dude minion > ~/answer.json
    * > jq . ~/answer.json
      """
      {
        "hookSpecificOutput": {
          "hookEventName": "PreToolUse",
          "permissionDecision": "deny",
          "permissionDecisionReason": "send the minion"
        }
      }
      """
