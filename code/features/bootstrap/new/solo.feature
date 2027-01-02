Feature: Solo

  Rule: A name alone makes a dude with no dom in your folder

    @roster:freenewbare
    Scenario: A name alone with no session makes a dude in the folder it is typed in
      * > cd ~/fig
      * > dude new robin
        | made: robin |
      * > ls ~/fig/.claude/dudes/robin
        """
        CLAUDE.local.md
        CLAUDE.md
        """
      * > cat ~/fig/.claude/dudes/robin/CLAUDE.md
        """
        You are robin.
        """

    @roster:freenew @dude:owl
    Scenario: A session with no roster row makes a dude with no dom
      * > cd ~/fig
      * > dude new robin
        | made: robin |
      * > dude ls robin
        """
        ❔ no dom
          robin
        """

    @roster:freenew @dude:wren
    Scenario: A caller typed inside its home makes the dude in the folder the home is in
      * > cd ~/loon/.claude/silos/wren
      * > dude new robin
        | made: robin |
      * > ls ~/loon/.claude/dudes
        | robin |

    @roster:freenewbare
    Scenario: A dude with no dom is a solo dude, and its home is its own folder
      * > cd ~/fig
      * > dude new robin
        | made: robin |
      * > dude solos
        | robin |
      * > ls ~/fig/.claude/dudes
        | robin |

  Rule: A dude with no dom lives as the other dudes

    @roster:freenew @dude:wren
    Scenario: A dude made with a color is listed by name
      * > cd ~/loon/.claude/silos/wren
      * > dude new robin color orange
        | made: robin |
      * > dude ls robin
        """
        ❔ no dom
          robin
        """

    @roster:freenew @dude:wren
    Scenario: The life of a dude with no dom
      * > cd ~/loon/.claude/silos/wren
      * > dude new robin
        | made: robin |
      * > dude robin off
        | off: robin |
      * > dude robin on
        | on: robin |
      * > dude robin mv heron
        | robin is heron now |
      * > dude heron rm
        | removed: heron |
      * > dude ls heron
        | heron is removed, bring it back with: dude heron on |
      * > dude heron -rm
        | back: heron |

    @roster:freenew
    Scenario: On with no job and no off row turns on a dude with no dom
      * > cd ~/loon
      * > dude wren on
        | on: wren |

  Rule: A solo prints its gig line

    @roster:roled
    Scenario: The solos of a set print their own gig line
      * > dude solos gig
        | wren  tends the wren yard |

    @roster:roled
    Scenario: The dudes of a set print only the gig line of a solo
      * > dude ls gig
        | wren  tends the wren yard |

  Rule: A fork prints the gig line of its parent

    @roster:roledgone
    Scenario: A fork of a removed dude prints the gig line of its parent
      * > dude wren ⑂ sprig gig
        | wren  tends the wren yard |

  Rule: A taken or bad name makes nothing

    @roster:freenew @dude:owl
    Scenario: A taken name fails
      * > cd ~/fig
      * > dude new wren
        | wren is there already |

    @roster:freenewbare
    Scenario Outline: A bad name with no dom makes nothing
      * > cd ~/fig
      * > dude new <word>
        | <message> |
      * > ls -a ~/fig
        """
        .
        ..
        .keep
        """

      Examples:
        | word   | message                       |
        | rob-in | Usage: dude FILTERS [COMMAND] |
        | robin* | Usage: dude FILTERS [COMMAND] |
        | idol   | idol is a command, use @idol  |
        | off    | off is a command, use @off    |
        | all    | all is a command, use @all    |

    @roster:freenew @dude:wren
    Scenario: A name whose old home is on disk with no roster row is taken
      * > ls ~/loon/.claude/silos
        | finch |
      * > cd ~/loon/.claude/silos/finch
      * > dude new finch
        | finch is there already |

  Rule: A removed dude says how to bring it back

    @roster:roledgone
    Scenario: A removed dude has no gig line
      * > dude wren gig
        | wren is removed, bring it back with: dude wren on |
