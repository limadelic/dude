Feature: Minion denies the main session of a dude legwork

  @roster:stops
  Scenario Outline: The main session of a dude is denied its <tool> call
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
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
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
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
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """

  @roster:stops @hook:bash_of_another_dude
  Scenario: Another dude is denied its Bash call too
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """

  @roster:stops @hook:bash_of_plain_claude
  Scenario: A plain claude session can do the work
    * > dude minion
      """
      """

  @roster:stops @hook:bash_with_no_row
  Scenario: A session with no row can do the work
    * > dude minion
      """
      """

  @roster:stops @hook:bash_with_no_row
  Scenario: A minion for one dude leaves a session with no row alone
    * > dude minion dune.sage
      """
      """

  @roster:linked @hook:bash_with_no_row
  Scenario: A session file that is a folder stops nothing
    * > dude minion
      """
      """

  @roster:stops @hook:bash_of_a_sub @jobs:new_minion
  Scenario: A sub of a dude can do the work
    * > dude minion
      """
      """

  @roster:stops
  Scenario Outline: A minion for one dude leaves <case> alone
    * > dude minion dune.sage
      """
      """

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
    * > dude minion @dude
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """

  @roster:stops @hook:another_dude
  Scenario: The name can come before minion
    * > dude dune.sage minion
      """
      """

  @roster:stops @hook:send_message
  Scenario: Another tool of the main session can do the work
    * > dude minion
      """
      """

  @roster:stops @hook:old_minion @jobs:old_minion
  Scenario: A minion older than 10 minutes is stopped
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"time is up: report what is done and what is left, then stop"}}
      """

  @roster:stops @hook:old_minion_message @jobs:old_minion
  Scenario: A minion older than 10 minutes can send a message
    * > dude minion
      """
      """

  @roster:stops
  Scenario Outline: The main session of a dude can <tool>
    * > dude minion
      """
      """

    @hook:read_plan
    Examples:
      | tool        |
      | read a plan |

    @hook:read_skill
    Examples:
      | tool         |
      | read a skill |

    @hook:read_command
    Examples:
      | tool           |
      | read a command |

    @hook:read_claude
    Examples:
      | tool             |
      | read a CLAUDE.md |

    @hook:agent_haiku_background
    Examples:
      | tool                                     |
      | send a minion on haiku in the background |

  @roster:stops
  Scenario Outline: The main session of a dude is told to ask for <file>
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion, and ask for only what you need"}}
      """

    @hook:read_lookup
    Examples:
      | file   |
      | a file |

    @hook:read_picture
    Examples:
      | file      |
      | a picture |

    @hook:read_agent
    Examples:
      | file     |
      | an agent |

  @roster:folders
  Scenario Outline: The main session of a dude can <tool> its own local
    * > dude minion
      """
      """

    @hook:own_local_read
    Examples:
      | tool |
      | Read |

    @hook:own_local_edit
    Examples:
      | tool |
      | Edit |

    @hook:own_local_write
    Examples:
      | tool  |
      | Write |

  @roster:folders
  Scenario Outline: The main session of a dude is denied <case>
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """

    @hook:another_file
    Examples:
      | case         |
      | another file |

    @hook:other_dude_local
    Examples:
      | case                                 |
      | an edit of the local of another dude |

    @hook:local_through_dots
    Examples:
      | case                       |
      | another local through dots |

    @hook:bash_on_own_local
    Examples:
      | case                  |
      | Bash on its own local |

  @roster:folders
  Scenario Outline: The main session of a dude can <case>
    * > dude minion
      """
      """

    @hook:other_dude_local_read
    Examples:
      | case                           |
      | read the local of another dude |

  @roster:stops
  Scenario Outline: The main session of a dude is told how to send <agent>
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"<reason>"}}
      """

    @hook:agent_foreground
    Examples:
      | agent                      | reason                            |
      | a minion in the foreground | send the minion in the background |

    @hook:agent_fork
    Examples:
      | agent  | reason                          |
      | a fork | send a haiku minion, not a fork |

    @hook:agent_not_haiku
    Examples:
      | agent                 | reason                           |
      | a minion not on haiku | send the minion with model haiku |

  @roster:agents
  Scenario Outline: The main session of a dude can send a minion on haiku by <file>
    * > dude minion
      """
      """

    @hook:agent_home_haiku
    Examples:
      | file         |
      | its own file |

    @hook:agent_project_haiku
    Examples:
      | file                 |
      | the file of the work |

  @roster:linked
  Scenario Outline: The main session of a dude can read a skill <way>
    * > dude minion
      """
      """

    @hook:read_file_link
    Examples:
      | way                 |
      | by a link to a file |

    @hook:read_folder_link
    Examples:
      | way                   |
      | by a link to a folder |

    @hook:read_from_claude
    Examples:
      | way                     |
      | from its folder .claude |

  @roster:linked
  Scenario Outline: The main session of a dude can edit its own local <case>
    * > dude minion
      """
      """

    @hook:own_local_link
    Examples:
      | case      |
      | by a link |

    @hook:own_local_missing
    Examples:
      | case              |
      | that is not there |

  @roster:linked
  Scenario Outline: The main session of a dude is denied an edit by <way>
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """

    @hook:local_link
    Examples:
      | way                    |
      | a link to another file |

    @hook:local_link_up
    Examples:
      | way                           |
      | a link and back up to its own |

    @hook:local_link_beside
    Examples:
      | way                             |
      | a link that ends beside its own |

  @roster:linked @hook:bash_of_a_parked_dude
  Scenario: A parked dude is denied its Bash call
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """

  @roster:stops @hook:old_minion
  Scenario: A minion with no log can do the work
    * > dude minion
      """
      """

  @roster:agents @hook:agent_no_text
  Scenario: The main session of a dude can send a minion with no text to read
    * > dude minion
      """
      """
