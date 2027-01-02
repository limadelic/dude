Feature: What the main session can read

  @roster:stops
  Scenario Outline: The main session of a dude can <tool>
    * > dude minion < ~/read/read_lookup.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion, and ask for only what you need"}}
      """
    * > dude minion < ~/<input>

    Examples:
      | tool             | input                  |
      | read a plan      | read/read_plan.json    |
      | read a skill     | read/read_skill.json   |
      | read a command   | read/read_command.json |
      | read a CLAUDE.md | read/read_claude.json  |

  @roster:stops
  Scenario Outline: A dude is told to ask for <file>
    * > dude minion < ~/<input>
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion, and ask for only what you need"}}
      """

    Examples:
      | file      | input                  |
      | a file    | read/read_lookup.json  |
      | a picture | read/read_picture.json |
      | an agent  | read/read_agent.json   |

  @roster:pictures
  Scenario: A dude listed in the pictures reads a picture
    * > dude minion < ~/read/read_picture_donny.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion, and ask for only what you need"}}
      """
    * > dude minion < ~/read/read_picture_walter.json

  @roster:pictures
  Scenario: A dude not in the pictures is told to ask for a picture
    * > dude minion < ~/read/read_picture_donny.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion, and ask for only what you need"}}
      """

  @roster:linked
  Scenario Outline: A dude can read a skill <way>
    * > dude minion < ~/read/read_lookup.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion, and ask for only what you need"}}
      """
    * > dude minion < ~/<input>

    Examples:
      | way                      | input                        |
      | by a link to a file      | read/read_file_link.json     |
      | by a link to a folder    | read/read_folder_link.json   |
      | from its folder .claude  | read/read_from_claude.json   |
