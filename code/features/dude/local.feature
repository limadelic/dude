@roster:whoami
Feature: Local prints the local of this session, or one section of it

  @dude:sprig
  Scenario: Local with no words prints the whole local of the caller
    * > dude local
      """
      # sprig

      ## Riley

      - keep the sprouts in the light

      ## Rules

      - keep the sprouts damp

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      """

  @dude:sprig
  Scenario: Local with a section prints that section
    * > dude local rules
      """
      ## Rules

      - keep the sprouts damp
      """

  @dude:sprig
  Scenario: Local with a part of a heading prints that section in any case
    * > dude local RILE
      """
      ## Riley

      - keep the sprouts in the light
      """

  @dude:sprig
  Scenario: Local with a section that is not there says so
    * > dude local nothing
      | no section named nothing |

  Scenario: Local with no session says so
    * > dude local
      | failed: no session |

  @roster:sprigless @dude:sprig
  Scenario: Local with no local file says so
    * > dude local
      | no local at fig/.claude/silos/lark/CLAUDE.local.sprig.md |

  @roster:bloom @dude:sprig
  Scenario: Local shows its New section, its todo and the whole file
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
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      # sprig

      ## New

      - sow the marigolds

      ## Riley

      - keep the sprouts in the light

      ## Rules

      - keep the sprouts damp

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      """

  @dude:sprig
  Scenario: Local with empty stdin prints the whole local
    * > dude local < /dev/null
      """
      # sprig

      ## Riley

      - keep the sprouts in the light

      ## Rules

      - keep the sprouts damp

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      """
