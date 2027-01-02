Feature: Print

  Rule: Local prints the whole local of the caller

    @roster:whoami @dude:sprig
    Scenario: Local with no words prints the whole local of the caller
      * > dude local
        """
        # sprig

        ## Riley

        - riley: keep the sprouts in the light

        ## Rules

        - keep the sprouts damp

        ## Plans

        - plant the beans

        ## Todo

        - water the sprouts
        """

    @roster:whoami @roster:bloom @dude:sprig
    Scenario: Local shows its New section and its todo
      * > dude local new
        """
        ## New

        - sow the marigolds
        """
      * > dude local todo
        """
        ## Todo

        - water the sprouts
        """

    @roster:whoami @dude:sprig
    Scenario: Local with empty stdin prints the whole local
      * > dude local < /dev/null
        """
        # sprig

        ## Riley

        - riley: keep the sprouts in the light

        ## Rules

        - keep the sprouts damp

        ## Plans

        - plant the beans

        ## Todo

        - water the sprouts
        """

  Rule: Local with a section prints that section

    @roster:whoami @dude:sprig
    Scenario: Local with a section prints that section
      * > dude local rules
        """
        ## Rules

        - keep the sprouts damp
        """

    @roster:whoami @dude:sprig
    Scenario Outline: Local with <word> prints the riley section
      * > dude local <word>
        """
        ## Riley

        - riley: keep the sprouts in the light
        """

      Examples:
        | word  |
        | riley |
        | RILE  |

  Rule: A dude name before local prints its local

    @roster:whoami @roster:roled
    Scenario: A dude name before local prints the whole local of that dude
      * > dude lark local
        """
        # lark

        - role: sings alone

        ## Riley

        - keep the choir in tune
        ## Todo

        - sing the high notes
        ## Rules

        - sing it loud
        ## Plans

        - book the hall

        ## Cards

        - #12: bake the bread, walter
        """

  Rule: The local is found from the session or the folder

    @roster:whoami @roster:plum
    Scenario Outline: With no dude in context the nearest local up the folders is the one
      * > cd <stand>
      * > dude local
        """
        <shown>
        - water the sprouts
        """

      Examples:
        | stand       | shown                       |
        | ~/plum      | ~/plum/CLAUDE.local.md      |
        | ~/plum/figs | ~/plum/CLAUDE.local.md      |
        | ~/plum/wren | ~/plum/wren/CLAUDE.local.md |

    @roster:whoami @roster:sprigless @dude:sprig
    Scenario: In its session a dude has its own local in any folder
      * > cd ~/work/plot/bed
      * > dude local
        | no local at ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md |

    @roster:whoami @roster:sprigless @dude:moth
    Scenario: A named session with no row shows the local of its folder
      * > cd ~/work/plot/bed
      * > dude local
        """
        ~/work/plot/bed/CLAUDE.local.md
        Bed note: the bed is full.
        """

    @roster:folders
    Scenario: A solo session in a subfolder gets the solo local
      * > dude local < ~/solo_in_subfolder.json
        """
        Your local: ~/zed/CLAUDE.local.md.
        """

    @roster:folders
    Scenario: An idol session in a subfolder gets the local of its dom
      * > dude local < ~/idol_in_subfolder.json
        """
        Your local: ~/reef/.claude/silos/sage/CLAUDE.local.md.
        """

    @roster:folders
    Scenario: A don gets the local in its dom folder
      * > dude local < ~/don_in_dom_folder.json
        """
        Your local: ~/bay/CLAUDE.local.md.
        """

    @roster:folders
    Scenario: An idol in a folder with its full name gets that local
      * > dude local < ~/idol_full_name.json
        """
        Your local: ~/moss/.claude/silos/moss.fern/CLAUDE.local.md.
        """

    @roster:folders
    Scenario: The home of a don wins over its dom folder
      * > dude local < ~/don_home_wins.json
        """
        Your local: ~/wren/CLAUDE.local.md.
        """

    @roster:folders
    Scenario: The short folder of an idol wins over the full one
      * > dude local < ~/idol_short_folder_wins.json
        """
        Your local: ~/fir/.claude/silos/lark/CLAUDE.local.md.
        """

    @roster:folders
    Scenario: An idol with no dom in its name gets the local in its home
      * > dude local < ~/idol_no_dom_name.json
        """
        Your local: ~/personas/lark/CLAUDE.local.md.
        """

  Rule: A section or local that is not there is said

    @roster:whoami @dude:sprig
    Scenario: Local with a section that is not there says so
      * > dude local nothing
        | no section named nothing |

    @roster:whoami @roster:sprigless @dude:sprig
    Scenario: Local with no local file says so
      * > dude local
        | no local at ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md |

    @roster:whoami @roster:roled
    Scenario: A dude name before local with no local says so
      * > dude fig.dash local
        | no local at ~/fig/.claude/silos/dash/CLAUDE.local.md |

  Rule: With no dude and no local it says how to start one

    @roster:whoami @roster:none
    Scenario: Local with no dude and no local above says how to start one
      * > dude local
        | no local here or above, start one with: dude set KEY WORDS |

    @roster:plain @roster:none
    Scenario: A section word with no dude at all follows the folder like local
      * > dude todo
        | no local here or above, start one with: dude set KEY WORDS |
