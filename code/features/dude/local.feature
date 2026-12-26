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
  Scenario Outline: Local with <word> prints the riley section
    * > dude local <word>
      """
      ## Riley

      - keep the sprouts in the light
      """

    Examples:
      | word  |
      | riley |
      | RILE  |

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
      | no local at ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md |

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
