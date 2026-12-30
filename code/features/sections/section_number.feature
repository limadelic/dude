@roster:whoami @dude:sprig
Feature: Todos rm and set change the items of a section by number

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

  Scenario: A caller that names another dude is refused with its own local
    * > dude heron todos rm 1
      """
      you can only write your own local: ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """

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

  Scenario: A section with no items says so when a number is cut
    * > dude todos rm 1
    * > dude todos rm 1
      """
      no item 1 in Todo
      """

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
