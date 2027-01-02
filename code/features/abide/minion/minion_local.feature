Feature: The local of a dude

  @roster:folders
  Scenario Outline: The main session of a dude can <tool> its own local
    * > dude minion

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

    @hook:other_dude_local_read
    Examples:
      | case                           |
      | read the local of another dude |

  @roster:linked
  Scenario Outline: The main session of a dude can edit its own local <case>
    * > dude minion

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
