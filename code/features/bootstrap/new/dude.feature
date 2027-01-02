Feature: Dude

  Rule: New makes a dude in a dom and shows it

    @roster:finches
    Scenario: New makes a solo in a dom and shows it
      * > dude new solo robin dom fig
        | made: robin |
      * > dude dom fig solos
        """
        🔴 fig
          robin
        """

    @roster:finches
    Scenario: A new solo shows in its dom
      * > dude new solo robin dom fig
        """
        made: robin
        """
      * > dude dom fig
        """
        🔴 fig
          ~fig
          ~fig.finch
          ~fig.heron
          robin
        """

    @roster:moving
    Scenario: A new dude in a plain dom is in its dom
      * > dude new robin dom fig color orange
        | made: robin |
      * > dude dom fig
        """
        🔴 fig
          robin
          wren
          wren ⑂ dew
        """

  Rule: A new dude goes in the dom of its caller

    @roster:byname @dude:wren
    Scenario Outline: A new dude goes in the dom of its caller
      * > dude <sentence>
        | made: robin |
      * > dude dom elm
        | robin |

      Examples:
        | sentence               |
        | new robin              |
        | new solo robin dom elm |

  Rule: A dom in the sentence sets the dom of the dude

    @roster:byname @dude:wren
    Scenario Outline: A dom given in the sentence sets the dom of the dude
      * > dude <sentence>
        | made: robin |
      * > dude dom fig
        | robin |

      Examples:
        | sentence          |
        | dom fig new robin |
        | new robin dom fig |

    @roster:byname @dude:wren
    Scenario: A new dude with a dom and a color is in that dom
      * > dude new robin dom elm color orange
        | made: robin |
      * > dude dom elm
        | robin |
      * > dude color robin
        """
        elm
          robin
        """
      * > ls ~/elm/.claude/dudes
        | robin |

  Rule: With no name new takes the next free number

    @roster:byname @dude:wren
    Scenario: The default dude takes the next free number
      * > dude new
        | made: dude |
      * > dude new
        | made: dude1 |
      * > dude new
        | made: dude2 |

    @roster:byname @dude:wren
    Scenario: A dude that is off keeps its name
      * > dude new
        | made: dude |
      * > dude dude off
        | off: dude |
      * > dude new
        | made: dude1 |

    @roster:byname @dude:wren
    Scenario: New with a color alone makes the default dude
      * > dude new color blue
        | made: dude |
      * > dude dom elm
        """
        elm
          dude
          swift
          wren
        """

  Rule: A color in the sentence still makes the dude

    @roster:byname @dude:wren
    Scenario Outline: A color in the same sentence still makes the dude
      * > dude <sentence>
        | made: robin |
      * > dude dom elm
        """
        elm
          robin
          swift
          wren
        """

      Examples:
        | sentence                       |
        | new robin color orange         |
        | new robin color orange dom elm |

  Rule: New writes the row of the dude in the roster

    @roster:freenewbare
    Scenario: A dude with no dom is a solo dude, and its home is its own folder
      * > cd ~/fig
      * > dude new robin
        | made: robin |
      * > dude solos
        | robin |
      * > ls ~/fig/.claude/dudes
        | robin |

    @roster:oldroster
    Scenario: A new dude goes into the old roster file, next to the solo wren
      * > cd ~/fig
      * > dude new robin
        | made: robin |
      * > dude solos
        | wren |
        | robin |
      * > ls -A ~/.claude
        """
        jobs
        launches
        projects
        """

  Rule: A name with @ is a dude

    @roster:freenew
    Scenario: New with @rm and @walter makes the dudes
      * > dude new @rm
        | made: rm |
      * > dude new @walter
        | made: walter |
      * > dude ls
        """
        ❔ no dom
          1  rm
          2  walter
          ~3  wren
        """

  Rule: A removed dude comes back as a new dude

    @roster:byname @dude:wren
    Scenario: A removed dude comes back as a new dude
      * > dude new solo gull dom elm
        | made: gull |

  Rule: A taken name, a bad name or a removed dom makes nothing

    @roster:finches
    Scenario: A dude that is there fails and does not change
      * > dude new solo otter dom fig
        | otter is there already |
      * > dude dom fig
        """
        🔴 fig
          ~fig
          ~fig.finch
          ~fig.heron
        """

    @roster:finches
    Scenario: A dude cannot go in a removed dom
      * > dude dom fig rm
        """
        removed: 🔴 fig
        removed: fig
        removed: fig.finch
        removed: fig.heron
        """
      * > dude new solo robin dom fig
        | dom fig is removed |

    @roster:byname @dude:wren
    Scenario Outline: A taken name fails and makes nothing
      * > dude new <name>
        | <name> is there already |

      Examples:
        | name  |
        | otter |
        | swift |

    @roster:byname @dude:wren
    Scenario Outline: A word that is not a name shows the usage
      * > dude new <word>
        | Usage: dude FILTERS [COMMAND] |

      Examples:
        | word   |
        | solo   |
        | rob-in |
        | robin* |

    @roster:byname @dude:wren
    Scenario Outline: A command word is refused with the @ form
      * > dude new <word>
        | <word> is a command, use @<word> |

      Examples:
        | word |
        | idol |
        | don  |
        | off  |

    @roster:byname @dude:wren
    Scenario: A taken name in other letters fails with the name of the roster
      * > dude new OTTER
        | otter is there already |

    @roster:byname @dude:wren
    Scenario: A default dude name that is taken fails
      * > dude new
        | made: dude |
      * > dude new dude
        | dude is there already |

    @roster:homeless
    Scenario: New refuses the name of a removed dude whose home is not known
      * > dude new walter
        """
        walter is there already
        """
      * > cat .claude/dudes/walter/notes.md
        """
        keep the rug
        """

    @roster:freenew
    Scenario Outline: A bare command word is refused and makes nothing
      * > dude new <word>
        | <word> is a command, use @<word> |
      * > dude ls
        """
        ❔ no dom
          ~1  wren
        """

      Examples:
        | word |
        | rm   |
        | off  |
        | ls   |
        | yolo |
