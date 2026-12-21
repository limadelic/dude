@roster:locals
Feature: The Locals section of a core lists its live forks

  Scenario: Rm of a fork drops its row from the Locals of the core
    * > dude silo otter ⑂ dew rm
      | removed: otter ⑂ dew |
      | exit 0 |
    * the Locals of "fig/.claude/silos/otter/CLAUDE.local.md" are
      | - fog: $HOME/fig/.claude/silos/otter/CLAUDE.local.fog.md |

  Scenario: -rm puts the row of the fork back
    * > dude silo otter ⑂ dew rm
    * > dude silo otter ⑂ dew -rm
      | back: otter ⑂ dew |
      | exit 0 |
    * the Locals of "fig/.claude/silos/otter/CLAUDE.local.md" are
      | - dew: $HOME/fig/.claude/silos/otter/CLAUDE.local.dew.md |
      | - fog: $HOME/fig/.claude/silos/otter/CLAUDE.local.fog.md |

  Scenario: Mv of a fork renames its row
    * > dude silo otter ⑂ dew mv otter ⑂ mist
      | otter ⑂ dew is otter ⑂ mist now |
      | exit 0 |
    * the Locals of "fig/.claude/silos/otter/CLAUDE.local.md" are
      | - mist: $HOME/fig/.claude/silos/otter/CLAUDE.local.mist.md |
      | - fog: $HOME/fig/.claude/silos/otter/CLAUDE.local.fog.md |

  Scenario: A core whose last fork is removed has no Locals section
    * > dude silo lark ⑂ dew rm
      | removed: lark ⑂ dew |
      | exit 0 |
    * the file "fig/.claude/silos/lark/CLAUDE.local.md" has no Locals section
