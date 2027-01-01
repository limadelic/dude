@roster:locals
Feature: The Locals section of a core lists its live forks

  Scenario: Rm of a fork drops its row from the Locals of the core
    * > dude otter ⑂ dew rm
      | removed: otter ⑂ dew |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
      """
      # otter

      ## Locals

      - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
      """

  Scenario: -rm puts the row of the fork back
    * > dude otter ⑂ dew rm
      | removed: otter ⑂ dew |
    * > dude otter ⑂ dew -rm
      | back: otter ⑂ dew |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
      | - dew: ~/fig/.claude/silos/otter/CLAUDE.local.dew.md |
      | - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md |

  Scenario: Mv of a fork renames its row
    * > dude otter ⑂ dew mv otter ⑂ mist
      | otter ⑂ dew is otter ⑂ mist now |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
      """
      # otter

      ## Locals

      - mist: ~/fig/.claude/silos/otter/CLAUDE.local.mist.md
      - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
      """

  Scenario: Mv of a fork moves its local to the new name
    * > dude "otter ⑂ dew" set task write the sheet
    * > dude "otter ⑂ dew" mv "otter ⑂ mist"
      | otter ⑂ dew is otter ⑂ mist now |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.mist.md
      | task: write the sheet |

  Scenario: A new fork after the mv of its name starts with an empty local
    * > dude otter new fork kit
      | made: otter ⑂ kit |
    * > dude "otter ⑂ kit" set task write the sheet
    * > dude "otter ⑂ kit" mv "otter ⑂ pip"
      | otter ⑂ kit is otter ⑂ pip now |
    * > dude otter new fork kit
      | made: otter ⑂ kit |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.kit.md
      """
      # otter ⑂ kit
      """

  Scenario: Mv of a new fork retitles its local
    * > dude otter new fork kit
      | 🔴 fig             |
      | ~otter            |
      | made: otter ⑂ kit |
    * > dude "otter ⑂ kit" mv "otter ⑂ pip"
      | otter ⑂ kit is otter ⑂ pip now |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.pip.md
      """
      # otter ⑂ pip
      """

  Scenario: A new fork that gets a plain name is titled with it
    * > dude otter new fork kit
      | 🔴 fig             |
      | ~otter            |
      | made: otter ⑂ kit |
    * > dude "otter ⑂ kit" mv pip
      | otter ⑂ kit is pip now |
    * > cat ~/fig/.claude/dudes/pip/CLAUDE.local.md
      """
      # pip
      """

  Scenario: Mv of a fork to a name of its own drops its row
    * > dude otter ⑂ dew mv crow
      | otter ⑂ dew is crow now |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
      """
      # otter

      ## Locals

      - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
      """

  Scenario: Mv of a core moves its fork rows to the Locals of the new name
    * > dude otter mv wren
      | otter is wren now |
    * > cat ~/fig/.claude/silos/wren/CLAUDE.local.md
      | - dew: ~/fig/.claude/silos/wren/CLAUDE.local.dew.md |
      | - fog: ~/fig/.claude/silos/wren/CLAUDE.local.fog.md |

  Scenario: A core whose last fork is removed has no Locals section
    * > dude lark ⑂ dew rm
      | removed: lark ⑂ dew |
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.md
      """
      # lark

      """

  Scenario: A new fork of a core gets its Locals row
    * > dude otter new fork kit
      | made: otter ⑂ kit |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
      """
      # otter

      ## Locals

      - dew: ~/fig/.claude/silos/otter/CLAUDE.local.dew.md
      - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
      - kit: ~/fig/.claude/silos/otter/CLAUDE.local.kit.md
      """

  Scenario: -rm of a fork restores its row
    * > dude otter new fork kit
      | 🔴 fig             |
      | ~otter            |
      | made: otter ⑂ kit |
    * > dude otter ⑂ kit rm
      | removed: otter ⑂ kit |
    * > dude otter ⑂ kit -rm
      | back: otter ⑂ kit |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
      """
      # otter

      ## Locals

      - dew: ~/fig/.claude/silos/otter/CLAUDE.local.dew.md
      - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
      - kit: ~/fig/.claude/silos/otter/CLAUDE.local.kit.md
      """

  Scenario: On of a new fork finds it on
    * > dude otter new fork kit
      | 🔴 fig             |
      | ~otter            |
      | made: otter ⑂ kit |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.kit.md
      """
      # otter ⑂ kit
      """
    * > dude otter ⑂ kit on
      | otter ⑂ kit is on already |

  @roster:kept
  Scenario: A local that was there before stays when a new fork takes its name
    * > dude otter new fork kit
      | made: otter ⑂ kit |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.kit.md
      """
      - riley: tune the kit
      """

  Scenario: A new fork of two cores gets a row in each core
    * > dude ls -forks new fork kit
      | made: otter ⑂ kit |
      | made: lark ⑂ kit  |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
      """
      # otter

      ## Locals

      - dew: ~/fig/.claude/silos/otter/CLAUDE.local.dew.md
      - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
      - kit: ~/fig/.claude/silos/otter/CLAUDE.local.kit.md
      """
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.md
      """
      # lark

      ## Locals

      - dew: ~/fig/.claude/silos/lark/CLAUDE.local.dew.md
      - kit: ~/fig/.claude/silos/lark/CLAUDE.local.kit.md
      """

  Scenario: A new fork of a core with a removed fork is made
    * > dude otter ⑂ dew rm
      | removed: otter ⑂ dew |
    * > dude otter new fork kit
      | made: otter ⑂ kit |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
      | - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md |
      | - kit: ~/fig/.claude/silos/otter/CLAUDE.local.kit.md |

  Scenario: A new fork of a dom with a removed fork is made
    * > dude otter ⑂ dew rm
      | removed: otter ⑂ dew |
    * > dude dom fig new fork kit
      """
      🔴 fig
        ~lark
        ~otter
      made: lark ⑂ kit
      made: otter ⑂ kit
      """

  Scenario: A new fork of the forks set makes nothing when a live fork is in it
    * > dude otter ⑂ dew rm
      | removed: otter ⑂ dew |
    * > dude forks new fork kit
      """
      🔴 fig
        ~lark ⑂ dew
        ~otter ⑂ fog
      lark ⑂ dew is a fork
      otter ⑂ fog is a fork
      """
    * > dude ls
      """
      🔴 fig
        ~1  lark
        ~2  otter
      """

  Scenario: A new fork of a dude and a fork makes nothing
    * > dude ls lark lark ⑂ dew new fork kit
      """
      lark ⑂ dew is a fork
      """
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.md
      """
      # lark

      ## Locals

      - dew: ~/fig/.claude/silos/lark/CLAUDE.local.dew.md
      """

  Scenario: A dude named without a fork word does not show its gone forks
    * > dude ls lark
      """
      🔴 fig
        ~lark
      """

  Scenario: A new fork of a dom gets a row in each core of the dom
    * > dude dom fig new fork kit
      | made: otter ⑂ kit |
      | made: lark ⑂ kit  |
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.md
      | - dew: ~/fig/.claude/silos/lark/CLAUDE.local.dew.md |
      | - kit: ~/fig/.claude/silos/lark/CLAUDE.local.kit.md |

  Scenario: A fork named by dude shows struck in the set print
    * > dude ls lark lark ⑂ dew
      """
      🔴 fig
        ~lark
        ~lark ⑂ dew
      """

  Scenario: The Locals of a core prints its items with numbers
    * > dude otter locals
      """
      otter
      1  dew: ~/fig/.claude/silos/otter/CLAUDE.local.dew.md
      2  fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
      """

  Scenario: rm 1 cuts the first item of the Locals of a core
    * > dude otter locals rm 1
    * > dude otter locals
      """
      otter
      1  fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
      """

  @roster:noid
  Scenario: A fork of a dude with no session is refused and the dude stays in solos
    * > dude otter new fork kit
      | otter has no session |
    * > dude solos
      | otter |
