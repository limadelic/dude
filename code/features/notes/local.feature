@roster:whoami
Feature: Local prints the local of this session, or one section of it

  @dude:sprig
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

      - riley: keep the sprouts in the light
      """

    Examples:
      | word  |
      | riley |
      | RILE  |

  @dude:sprig
  Scenario: Local with a section that is not there says so
    * > dude local nothing
      | no section named nothing |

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
  Scenario: In its session a dude has its own local in any folder
    * > cd ~/work/plot/bed
    * > dude local
      | no local at ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md |

  @roster:sprigless @dude:moth
  Scenario: A named session with no row shows the local of its folder
    * > cd ~/work/plot/bed
    * > dude local
      """
      ~/work/plot/bed/CLAUDE.local.md
      Bed note: the bed is full.
      """

  @roster:none
  Scenario: Local with no dude and no local above says how to start one
    * > dude local
      | no local here or above, start one with: dude set KEY WORDS |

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

      - riley: keep the sprouts in the light

      ## Rules

      - keep the sprouts damp

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      """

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

  @roster:roled
  Scenario: A fork name before local prints the local of that fork
    * > dude "wren ⑂ sprig" local
      """
      # sprig

      ## Todo

      - water the sprouts
      - call the yard
      ## Rules

      - keep it short
      """

  @roster:roled
  Scenario: A dude name before local with no local says so
    * > dude fig.dash local
      | no local at ~/fig/.claude/silos/dash/CLAUDE.local.md |

  @roster:forkshort @dude:lark
  Scenario: A command word before todo is the caller's section, not a fork's
    * > dude local todo
      """
      ## Todo

      - sing the high notes
      """

  @roster:forkshort @dude:lark
  Scenario: A full fork name before todo prints the todo of that fork
    * > dude "lark ⑂ local" todo
      """
      lark ⑂ local
      1  hum the local
      """
