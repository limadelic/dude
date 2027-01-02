Feature: The local of a dude

  @roster:ownlocal
  Scenario Outline: The main session of a dude can <tool> its own local
    * > dude minion < ~/local/another_file.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude minion < ~/<input>

    Examples:
      | tool  | input                      |
      | Read  | local/own_local_read.json  |
      | Edit  | local/own_local_edit.json  |
      | Write | local/own_local_write.json |

  @roster:ownlocal
  Scenario Outline: A dude is denied <case>
    * > dude minion < ~/<input>
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """

    Examples:
      | case                                 | input                              |
      | another file                         | local/another_file.json            |
      | an edit of the local of another dude | local/other_dude_local.json        |
      | another local through dots           | local/local_through_dots.json      |
      | Bash on its own local                | local/bash_on_own_local.json       |

  @roster:ownlocal
  Scenario Outline: A dude can <case>
    * > dude minion < ~/local/other_dude_local.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude minion < ~/local/other_dude_local_read.json

    Examples:
      | case                           |
      | read the local of another dude |

  @roster:linked
  Scenario Outline: A dude can edit its own local <case>
    * > dude minion < ~/local/local_link.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """
    * > dude minion < ~/<input>

    Examples:
      | case              | input                        |
      | by a link         | local/own_local_link.json    |
      | that is not there | local/own_local_missing.json |

  @roster:linked
  Scenario Outline: A dude is denied an edit by <way>
    * > dude minion < ~/<input>
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """

    Examples:
      | way                             | input                           |
      | a link to another file          | local/local_link.json           |
      | a link and back up to its own   | local/local_link_up.json        |
      | a link that ends beside its own | local/local_link_beside.json    |
