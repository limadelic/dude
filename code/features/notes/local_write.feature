Feature: Local writes a key line in the local of a dude

  @roster:whoami @dude:sprig
  Scenario: A key with words is added after the last line of the Todo
    * > dude local task write the sheet
      | - task: write the sheet |
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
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
      - task: write the sheet
      """

  @roster:whoami @dude:sprig
  Scenario: A key that is already in the local is replaced where it stands
    * > dude local task write the sheet
      | - task: write the sheet |
    * > dude local task bake the bread
      | - task: bake the bread |
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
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
      - task: bake the bread
      """

  @roster:whoami @dude:sprig
  Scenario: The caller writes its own local when it names itself
    * > dude "lark ⑂ sprig" local task write the sheet
      | - task: write the sheet |

  @roster:whoami @dude:sprig
  Scenario: A caller that names another dude is refused with its own local
    * > dude heron local dew is down
      | failed: you can only write your own local: ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md |

  @roster:roled
  Scenario: A plain shell writes the local of another dude
    * > dude otter local dew is down
      | - dew: is down |

  @roster:whoami @dude:sprig
  Scenario: The riley is refused for a caller
    * > dude local riley is down
      | failed: only the human writes the riley |

  @roster:plainlocal
  Scenario: A key with words in a plain shell with no name fails with no session
    * > dude local role nest
      | failed: run this in a dude's session, with ! in front |

  @roster:roled
  Scenario: A dude with no local file is refused with the missing text
    * > dude fig.dash local role nest
      | failed: No local for fig.dash: ask dude to add your row. |
