Feature: Local show
  The local is the CLAUDE.local.md of one dude, with its goal (Riley), its tasks (Todo) and its rules; local prints it or one section, and in a plain shell, a terminal that is no dude, the nearest local up the folders.
  Each dom has one don, the dude that stands first in it, and an idol is the model of a role, a kind of job, with a clone in each dom.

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

    @roster:bloom @dude:sprig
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

  Rule: A dude name before local prints its local

    @roster:roled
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

  Rule: A section word with no name prints that section of the caller

    @roster:whoami @dude:sprig
    Scenario Outline: A section word with no name prints that section of the caller, for <word>
      * > dude <verb>
        """
        lark ⑂ sprig
        <line>
        """
      Examples:
        | verb  | line                                   |
        | todo  | 1  water the sprouts                  |
        | riley | - riley: keep the sprouts in the light |
        | plans | 1  plant the beans                    |

  Rule: In a plain shell, a section word prints the section of the dude named dude

    @roster:plain
    Scenario Outline: A section word in a plain shell prints that section of dude
      * > dude <word>
        """
        dude
        <line>
        """
      Examples:
        | word  | line             |
        | plans | 1  plan the night |
        | todos | no todos         |
        | riley | no riley         |

  Rule: The local is found from the session or the folder

    @roster:plum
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

    @roster:sprigless @dude:sprig
    Scenario: From any folder a dude looks for its own local
      * > cd ~/work/plot/bed
      * > dude local
        | no local at ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md |

    @roster:sprigless @dude:sprig
    Scenario: Local with no local file says so
      * > dude local
        | no local at ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md |

    @roster:sprigless @dude:moth
    Scenario: A named session that is not in the list of dudes shows the local of its folder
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
    Scenario: A folder with the short name of an idol wins over the folder with its full name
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

    @roster:roled
    Scenario: A dude name before local with no local says so
      * > dude fig.dash local
        | no local at ~/fig/.claude/silos/dash/CLAUDE.local.md |

  Rule: With no dude and no local it says how to start one

    @roster:none
    Scenario: Local with no dude and no local above says how to start one
      * > dude local
        | no local here or above, start one with: dude set KEY WORDS |

    @roster:none
    Scenario: A section word with no dude at all follows the folder like local
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """
      * > dude todo
        | no local here or above, start one with: dude set KEY WORDS |

  Rule: A session not in the list of dudes, with no local, is told to start one

    @roster:whoami @dude:moth
    Scenario: A caller that is not in the list of dudes, with no local up the folders, is told to start one
      * > dude ls moth
        | no dude named moth |
      * > dude todo
        | no local here or above, start one with: dude set KEY WORDS |
