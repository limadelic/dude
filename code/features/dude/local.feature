@roster:whoami
Feature: Local prints the local of this session, or one section of it

  Scenario: Local with no words prints the whole local of the caller
    * I am lark ⑂ sprig
    * > dude local
    * the screen shows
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
    * the exit is 0

  Scenario: Local with a section prints that section
    * I am lark ⑂ sprig
    * > dude local rules
    * the screen shows
      """
      ## Rules

      - keep the sprouts damp
      """
    * the exit is 0

  Scenario: Local with a part of a heading prints that section in any case
    * I am lark ⑂ sprig
    * > dude local RILE
    * the screen shows
      """
      ## Riley

      - keep the sprouts in the light
      """
    * the exit is 0

  Scenario: Local with a section that is not there exits 1
    * I am lark ⑂ sprig
    * > dude local nothing
      | no section named nothing | |
      | exit 1 | |

  Scenario: Local with no session exits 1
    * > dude local
      | failed: no session | |
      | exit 1 | |

  Scenario: Local with no local file exits 1
    * I am lark ⑂ sprig
    * the local "$HOME/fig/.claude/silos/lark/CLAUDE.local.sprig.md" is missing
    * > dude local
      | no local at | fig/.claude/silos/lark/CLAUDE.local.sprig.md |
      | exit 1 | |

  Scenario: Local never changes the file
    * I am lark ⑂ sprig
    * the local "$HOME/fig/.claude/silos/lark/CLAUDE.local.sprig.md" is saved
    * > dude local
    * > dude local rules
    * the local "$HOME/fig/.claude/silos/lark/CLAUDE.local.sprig.md" is unchanged

  Scenario: Local with empty stdin prints the whole local
    * I am lark ⑂ sprig
    * > dude local < /dev/null
    * the screen shows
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
    * the exit is 0

  Scenario: Help lists local
    * > dude --help
      | local [SECTION] | Print the local of this session |
    * the exit is 0
