Feature: How to send a minion

  @roster:stops
  Scenario Outline: The main session of a dude is told how to send <agent>
    * > dude minion > ~/answer.json
    * > jq . ~/answer.json
      """
      {
        "hookSpecificOutput": {
          "hookEventName": "PreToolUse",
          "permissionDecision": "deny",
          "permissionDecisionReason": "<reason>"
        }
      }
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

    @hook:agent_no_owner
    Examples:
      | agent                  | reason                                             |
      | a minion with no owner | open the prompt with owner: NAME, one of @reed |

    @hook:agent_other_owner
    Examples:
      | agent                        | reason                                  |
      | a minion for the job of reed | that is the job of @reed, send it there |

  @roster:stops
  Scenario Outline: The main session of a dude can <tool>
    * > dude minion

    @hook:agent_haiku_background
    Examples:
      | tool                                     |
      | send a minion on haiku in the background |

  @roster:agents
  Scenario Outline: The main session of a dude can send a minion on haiku by <file>
    * > dude minion

    @hook:agent_home_haiku
    Examples:
      | file         |
      | its own file |

    @hook:agent_project_haiku
    Examples:
      | file                 |
      | the file of the work |

  @roster:agents @hook:agent_no_text
  Scenario: The main session of a dude can send a minion with no text to read
    * > dude minion
