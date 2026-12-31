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

  @roster:linked @dude:dune
  Scenario Outline: The main session of a dude cannot edit <way>
    * > Edit(<path>)
      | send the minion |

    Examples:
      | way                                                        | path                           |
      | the local of reef through a link in dune                     | ~/dune/link.md                 |
      | the local of reef through a link in dune and back up         | ~/dune/in/../CLAUDE.local.md   |
      | the local of dune through a link in reef and back up         | ~/reef/out/../CLAUDE.local.md  |

  @roster:folders
  Scenario: The main session of a dude cannot read its own local with Bash
    * > Bash(cat ~/dune/.claude/silos/sage/CLAUDE.local.md)
      | send the minion |

  @roster:linked @dude:dune
  Scenario Outline: The main session of a dude can edit <case>
    * > Edit(<path>)
      | allowed |

    Examples:
      | case                                  | path                  |
      | its own local through a link to dune  | ~/way/CLAUDE.local.md |

  @roster:linked @dude:reed
  Scenario Outline: The main session of a dude can edit <case>
    * > Edit(<path>)
      | allowed |

    Examples:
      | case                                  | path                   |
      | a local of reed that is not there yet | ~/reed/CLAUDE.local.md |
