Feature: The local of a dude

  @roster:folders
  Scenario: The main session of a dude can read its own local
    * > Read(~/dune/.claude/silos/sage/CLAUDE.local.md)
      | allowed |

  @roster:folders
  Scenario: The main session of a dude can edit its own local
    * > Edit(~/dune/.claude/silos/sage/CLAUDE.local.md)
      | allowed |

  @roster:folders
  Scenario: The main session of a dude can write its own local
    * > Write(~/dune/.claude/silos/sage/CLAUDE.local.md)
      | allowed |

  @roster:folders
  Scenario: The main session of a dude cannot edit another file beside its own local
    * > Edit(~/dune/.claude/silos/sage/notes/.keep)
      | send the minion |

  @roster:folders
  Scenario: The main session of a dude cannot edit the local of another dude
    * > Edit(~/reef/.claude/silos/sage/CLAUDE.local.md)
      | send the minion |

  @roster:folders
  Scenario: The main session of a dude cannot edit another local through dots
    * > Edit(~/dune/.claude/silos/sage/../../../../zed/CLAUDE.local.md)
      | send the minion |

  @roster:folders
  Scenario: The main session of a dude can read the local of another dude
    * > Read(~/reef/.claude/silos/sage/CLAUDE.local.md)
      | allowed |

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

  @roster:folders
  Scenario Outline: The main session of a dude is denied <case>
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion"}}
      """

    @hook:bash_on_own_local
    Examples:
      | case                  |
      | Bash on its own local |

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
