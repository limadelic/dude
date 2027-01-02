Feature: By number

  Rule: Rm cuts the numbered items with their rows

    @roster:whoami @dude:sprig
    Scenario: rm cuts the numbered items with their rows
      * > dude set one first
      * > dude set two second
      * > dude set three third
      * > dude todos rm 2 4
      * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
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
        - two: second
        """

    @roster:whoami @dude:sprig
    Scenario: A caller that names itself cuts its items
      * > dude set one first
      * > dude "lark ⑂ sprig" todos rm 2
      * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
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
    Scenario: A number given twice cuts its item once
      * > dude set one first
      * > dude todos rm 1 1
      * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
        """
        # sprig

        ## Riley

        - riley: keep the sprouts in the light

        ## Rules

        - keep the sprouts damp

        ## Plans

        - plant the beans

        ## Todo

        - one: first
        """

    @roster:planned
    Scenario: Plans rm cuts the plan with that number and the other stays
      * > dude lark plans
        """
        lark
        1  hall: how the lark hall is built, ~/.claude/plans/lark-hall.md
        2  moon: plans/moon.md
        """
      * > dude lark plans rm 1
      * > dude lark plans
        """
        lark
        1  moon: plans/moon.md
        """

    @roster:checked
    Scenario: Rules rm cuts the rule with that number and the others stay
      * > dude moth.gnat rules
        """
        moth.gnat
        1  tone: plain words
        2  scope: gnat only
        3  gig: plain words, one job.
        """
      * > dude moth.gnat rules rm 2
      * > dude moth.gnat rules
        """
        moth.gnat
        1  tone: plain words
        2  gig: plain words, one job.
        """

  Rule: Set changes the words of an item and keeps its key

    @roster:whoami @dude:sprig
    Scenario: set changes the words of a keyed item and keeps its key
      * > dude set one first
      * > dude todos set 2 "second now"
      * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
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
        - one: second now
        """

    @roster:whoami @dude:sprig
    Scenario: set changes the whole text of an item with no key
      * > dude todos set 1 "water the beans"
      * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
        """
        # sprig

        ## Riley

        - riley: keep the sprouts in the light

        ## Rules

        - keep the sprouts damp

        ## Plans

        - plant the beans

        ## Todo

        - water the beans
        """

    @roster:whoami @dude:sprig
    Scenario: set keeps the key of a keyed item and changes its words
      * > dude set grow old
      * > dude todos set 2 new
      * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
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
        - grow: new
        """

  Rule: A plain shell cuts in the nearest or named local

    @roster:roled
    Scenario: A plain shell cuts the items of another dude
      * > dude lark todos rm 1
      * > dude lark todos
        | lark |
        | no todos |

    @roster:roled @roster:plum
    Scenario: A cut by number in a plain shell prints its path like set does
      * > cd ~/plum/figs
      * > dude set role nest
        """
        ~/plum/CLAUDE.local.md
        """
      * > dude todos rm 1
        """
        ~/plum/CLAUDE.local.md
        """
      * > cat ~/plum/CLAUDE.local.md
        """
        - water the sprouts

        ## Todo
        """

  Rule: The riley cannot be cut by number

    @roster:whoami @dude:sprig
    Scenario: The riley cannot be cut by number
      * > dude riley rm 1
        """
        riley cannot be numbered, change it with: dude set riley WORDS
        """
      * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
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

    @roster:roled
    Scenario: The riley of another dude cannot be cut, the refusal names it
      * > dude otter riley rm 1
        """
        riley cannot be numbered, change it with: dude otter set riley WORDS
        """

  Rule: A number or item that is not there cuts nothing

    @roster:whoami @dude:sprig
    Scenario: A number that is not there cuts nothing
      * > dude set one first
      * > dude todos rm 9
        """
        no item 9 in Todo
        """
      * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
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
        - one: first
        """

    @roster:whoami @dude:sprig
    Scenario: A section with no items says so when a number is cut
      * > dude todos rm 1
      * > dude todos rm 1
        """
        no item 1 in Todo
        """

    @roster:whoami @dude:sprig
    Scenario: A cut with a number that is not there cuts nothing, even a good one
      * > dude todos rm 1 9
        """
        no item 9 in Todo
        """
      * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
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

    @roster:plainplans
    Scenario: A cut by number in a plain section says there is no item
      * > dude dude plans
        """
        dude
        The plans are kept in the plans folder, one file each.
        """
      * > dude dude plans rm 1
        | no item 1 in Plans |
      * > dude dude plans
        """
        dude
        The plans are kept in the plans folder, one file each.
        """

  Rule: A wrong caller, name or word is refused

    @roster:whoami @dude:sprig
    Scenario: A caller that names another dude is refused with its own local
      * > dude heron todos rm 1
        """
        you can only write your own local: ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
        """

    @roster:whoami @dude:sprig
    Scenario Outline: A refused todos rm or set prints one line and changes nothing
      * > dude set one first
      * > dude todos <cut>
        """
        <output>
        """
      * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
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
        - one: first
        """

      Examples:
        | cut     | output                                      |
        | rm      | rm takes item numbers, try: dude todos rm 1 |
        | rm x    | Usage: dude FILTERS [COMMAND]               |
        | rm 1x   | Usage: dude FILTERS [COMMAND]               |
        | rm 0    | Usage: dude FILTERS [COMMAND]               |
        | rm 1 0  | Usage: dude FILTERS [COMMAND]               |
        | set 1   | Usage: dude FILTERS [COMMAND]               |
        | set 0 words | Usage: dude FILTERS [COMMAND]           |
        | set x words | Usage: dude FILTERS [COMMAND]           |
        | set     | Usage: dude FILTERS [COMMAND]               |
        | set 1 "" | Usage: dude FILTERS [COMMAND]              |

    @roster:whoami @dude:sprig
    Scenario: A cut through a name that is not a dude changes nothing
      * > dude set one first
      * > dude solos todos rm 1
        """
        name one dude, try: dude NAME todos rm 1
        """
      * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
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
        - one: first
        """
