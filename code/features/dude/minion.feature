Feature: Minion denies the main session of a dude legwork

  @roster:stops
  Scenario Outline: The main session of a dude is denied its <tool> call
    * > dude minion dune.sage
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
      | tool |
      | Write |

  @roster:stops @hook:bash_of_dude
  Scenario: The dude itself is denied its Bash call
    * > dude minion dude
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """

  @roster:stops @hook:bash_of_a_sub
  Scenario: A sub of a dude can do the work
    * > dude minion dune.sage
      """
      """

  @roster:stops @hook:fork_of_a_dude
  Scenario: A fork of a dude can do the work
    * > dude minion dune.sage
      """
      """

  @roster:stops @hook:another_dude
  Scenario: Another dude can do the work
    * > dude minion reed
      """
      """

  @roster:stops @hook:read
  Scenario: Another tool of the main session can do the work
    * > dude minion dune.sage
      """
      """

  @roster:folders
  Scenario Outline: The main session of a dude can <tool> its own local
    * > dude minion dune.sage
      """
      """

    @hook:own_local_edit
    Examples:
      | tool |
      | Edit |

    @hook:own_local_write
    Examples:
      | tool |
      | Write |

  @roster:folders
  Scenario Outline: The main session of a dude is denied <case>
    * > dude minion dune.sage
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """

    @hook:another_file
    Examples:
      | case         |
      | another file |

    @hook:other_dude_local
    Examples:
      | case                      |
      | the local of another dude |

    @hook:local_through_dots
    Examples:
      | case                       |
      | another local through dots |

    @hook:bash_on_own_local
    Examples:
      | case                  |
      | Bash on its own local |

  @roster:stops @hook:old_minion @jobs:old_minion
  Scenario: A minion older than 10 minutes is stopped
    * > dude minion dune.sage
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"time is up: report what is done and what is left, then stop"}}
      """
