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
      | - dew: ~/fig/.claude/silos/otter/CLAUDE.local.dew.md |
      | - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md |
      | - kit: ~/fig/.claude/silos/otter/CLAUDE.local.kit.md |

  Scenario: -rm of a fork with no session restores its row
    * > dude otter new fork kit
    * > dude otter ⑂ kit rm
      | removed: otter ⑂ kit |
    * > dude otter ⑂ kit -rm
      | failed: no session: otter ⑂ kit |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
      | - dew: ~/fig/.claude/silos/otter/CLAUDE.local.dew.md |
      | - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md |
      | - kit: ~/fig/.claude/silos/otter/CLAUDE.local.kit.md |

  Scenario: On of a new fork with no session fails
    * > dude otter new fork kit
    * > dude otter ⑂ kit on
      | failed: no session: otter ⑂ kit |

  Scenario: A new fork of two cores gets a row in each core
    * > dude ls -forks new fork kit
      | made: otter ⑂ kit |
      | made: lark ⑂ kit |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
      | - dew: ~/fig/.claude/silos/otter/CLAUDE.local.dew.md |
      | - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md |
      | - kit: ~/fig/.claude/silos/otter/CLAUDE.local.kit.md |
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.md
      | - dew: ~/fig/.claude/silos/lark/CLAUDE.local.dew.md |
      | - kit: ~/fig/.claude/silos/lark/CLAUDE.local.kit.md |

  Scenario: A new fork of a core and a fork makes a row in the core only
    * > dude ls lark lark ⑂ dew new fork kit
      | made: lark ⑂ kit |
      | failed: lark ⑂ dew is a fork |
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.md
      | - dew: ~/fig/.claude/silos/lark/CLAUDE.local.dew.md |
      | - kit: ~/fig/.claude/silos/lark/CLAUDE.local.kit.md |

  Scenario: A fork named by dude shows struck in the set print
    * > dude ls lark lark ⑂ dew new fork kit
      | ~lark ⑂ dew |
      | made: lark ⑂ kit |
      | failed: lark ⑂ dew is a fork |

  Scenario: A dude named without a fork word does not show its gone forks
    * > dude ls lark
      """
      🔴 fig
        ~lark
      """

  Scenario: A new fork of a dom gets a row in each core of the dom
    * > dude dom fig new fork kit
      | made: otter ⑂ kit |
      | made: lark ⑂ kit |
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.md
      | - dew: ~/fig/.claude/silos/lark/CLAUDE.local.dew.md |
      | - kit: ~/fig/.claude/silos/lark/CLAUDE.local.kit.md |
