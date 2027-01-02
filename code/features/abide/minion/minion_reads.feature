Feature: What the main session can read

  @roster:stops
  Scenario Outline: The main session of a dude can <tool>
    * > dude minion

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

  @roster:stops
  Scenario Outline: The main session of a dude is told to ask for <file>
    * > dude minion > ~/answer.json
    * > jq . ~/answer.json
      """
      {
        "hookSpecificOutput": {
          "hookEventName": "PreToolUse",
          "permissionDecision": "deny",
          "permissionDecisionReason": "send the minion, and ask for only what you need"
        }
      }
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

  @roster:pictures
  @hook:read_picture_walter
  Scenario: A dude listed in the pictures of its settings reads a picture
    * > dude minion

  @roster:pictures
  @hook:read_picture_donny
  Scenario: A dude not listed in the pictures is told to ask for a picture
    * > dude minion > ~/answer.json
    * > jq . ~/answer.json
      """
      {
        "hookSpecificOutput": {
          "hookEventName": "PreToolUse",
          "permissionDecision": "deny",
          "permissionDecisionReason": "send the minion, and ask for only what you need"
        }
      }
      """

  @roster:linked
  Scenario Outline: The main session of a dude can read a skill <way>
    * > dude minion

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
