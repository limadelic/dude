Feature: What the main session can read

  @roster:stops @dude:dune.sage
  Scenario: The main session of dune.sage can read a plan of its own
    * > Read(~/.claude/plans/faults.md)
      | allowed |

  @roster:stops @dude:dune.sage
  Scenario: The main session of dune.sage can read a skill of its own
    * > Read(~/.claude/skills/comms/SKILL.md)
      | allowed |

  @roster:stops @dude:dune.sage
  Scenario: The main session of dune.sage can read a command of its own
    * > Read(~/.claude/commands/dude.md)
      | allowed |

  @roster:stops @dude:dune.sage
  Scenario: The main session of dune.sage can read its own CLAUDE.md
    * > Read(~/.claude/CLAUDE.md)
      | allowed |

  @roster:stops @dude:dune.sage
  Scenario: The main session of dune.sage is told to send the minion for a file that is a lookup
    * > Read(~/x/notes.txt)
      | send the minion, and ask for only what you need |

  @roster:stops @dude:dune.sage
  Scenario: The main session of dune.sage is told to send the minion for a picture
    * > Read(~/x/pic.png)
      | send the minion, and ask for only what you need |

  @roster:stops @dude:dune.sage
  Scenario: The main session of dune.sage is told to send the minion for an agent file
    * > Read(~/.claude/agents/ken.md)
      | send the minion, and ask for only what you need |

  @roster:pictures @dude:walter
  Scenario: A dude listed in the pictures of its settings can read a picture
    * > Read(~/x/pic.png)
      | allowed |

  @roster:linked
  Scenario: The main session of a dude can read a skill by a link to a file
    * > Read(~/notes/SKILL.md)
      | allowed |

  @roster:linked
  Scenario: The main session of a dude can read a skill by a link to a folder
    * > Read(~/den/skills/s/SKILL.md)
      | allowed |

  @roster:linked
  Scenario: The main session of a dude can read a skill from its folder .claude
    * > cd ~/store/.claude
      | $HOME/store/.claude |
    * > Read(skills/s/SKILL.md)
      | allowed |
