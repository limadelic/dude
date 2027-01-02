Feature: Local

  Rule: Eli local prints each fault of the local

    @roster:whoami @dude:sprig
    Scenario: Eli local prints each fault of the local of this session
      * > dude eli local
        | local/shape "## Plans" must come right after "## Riley" |
        | local/keyed must be "- <key>: <words>"                  |

    @roster:whoami @roster:tidy @dude:dusk
    Scenario: Eli local prints nothing when the local of this session is clean
      * > cat ~/fig/.claude/silos/dusk/CLAUDE.local.md
        """
        # dusk

        ## Riley

        - gig: keep the tide low

        ## Todo

        - water: the sprouts

        ## Rules

        - damp: keep the sprouts damp
        """
      * > dude eli local

    @roster:plain
    Scenario: Eli local checks the local of dude when no session is set
      * > dude eli local
        | local/gig needs a gig line             |
        | local/keyed must be "- <key>: <words>" |

    @roster:plain
    Scenario: Eli local prints the home as ~
      * > dude eli local
        | ~/fig/.claude/silos/dude/CLAUDE.local.md:1 local/gig needs a gig line             |
        | ~/fig/.claude/silos/dude/CLAUDE.local.md:5 local/keyed must be "- <key>: <words>" |

  Rule: Eli local takes a set or the name of a dude

    @roster:whoami
    Scenario: Eli local with a set in front shows what ls eli shows
      * > dude ls eli local
        | fig                                                                  |
        | ~heron                                                                 |
        | ~/fig/.claude/silos/heron/CLAUDE.local.md:1 local/gig needs a gig line |
        | ~/fig/.claude/silos/heron/CLAUDE.local.md:5 local/keyed must be       |
        | 1 of 3 fail, 2 have no local                                           |

    @roster:whoami
    Scenario: Eli local with a name in front or behind lints that dude like eli does
      * > dude lark eli local
        """
        0 of 1 fail, 1 has no local
        """
      * > dude eli local lark
        """
        0 of 1 fail, 1 has no local
        """

  Rule: No local file is said with where it should be

    @roster:whoami @dude:dusk
    Scenario: Eli local says where the local should be when the file is not there
      * > dude eli local
        | no local at ~/fig/.claude/silos/dusk/CLAUDE.local.md |

    @roster:plain @roster:plainless
    Scenario: Eli local with no local file says so
      * > dude eli local
        | no local at ~/fig/.claude/silos/dude/CLAUDE.local.md |
