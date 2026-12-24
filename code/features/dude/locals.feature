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
    * the Locals of "fig/.claude/silos/otter/CLAUDE.local.md" are
      | - fog: $HOME/fig/.claude/silos/otter/CLAUDE.local.fog.md |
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

  Scenario: Mv of a core moves its fork rows to the Locals of the new name
    * > dude silo otter mv wren
      | otter is wren now |
      | exit 0 |
    * the Locals of "fig/.claude/silos/wren/CLAUDE.local.md" are
      | - dew: $HOME/fig/.claude/silos/wren/CLAUDE.local.dew.md |
      | - fog: $HOME/fig/.claude/silos/wren/CLAUDE.local.fog.md |

  Scenario: A core whose last fork is removed has no Locals section
    * > dude silo lark ⑂ dew rm
      | removed: lark ⑂ dew |
      | exit 0 |
    * the file "fig/.claude/silos/lark/CLAUDE.local.md" has no Locals section

  Scenario: A new fork of a core gets its roster row and its Locals row
    * > dude silo otter new fork kit
      | made: otter ⑂ kit |
      | exit 0 |
    * the roster row of "otter ⑂ kit" is
      | dom    | fig         |
      | parent | otter       |
      | fork   | kit         |
    * the Locals of "fig/.claude/silos/otter/CLAUDE.local.md" are
      | - dew: $HOME/fig/.claude/silos/otter/CLAUDE.local.dew.md |
      | - fog: $HOME/fig/.claude/silos/otter/CLAUDE.local.fog.md |
      | - kit: $HOME/fig/.claude/silos/otter/CLAUDE.local.kit.md |

  Scenario: -rm of a fork with no session restores its row and makes no claude call
    * > dude silo otter new fork kit
      | exit 0 |
    * > dude silo otter ⑂ kit rm
      | removed: otter ⑂ kit |
      | exit 0 |
    * > dude silo otter ⑂ kit -rm
      | failed: no session: otter ⑂ kit |
      | exit 1 |
    * no claude call was made
    * the Locals of "fig/.claude/silos/otter/CLAUDE.local.md" are
      | - dew: $HOME/fig/.claude/silos/otter/CLAUDE.local.dew.md |
      | - fog: $HOME/fig/.claude/silos/otter/CLAUDE.local.fog.md |
      | - kit: $HOME/fig/.claude/silos/otter/CLAUDE.local.kit.md |

  Scenario: A new fork makes no claude call
    * > dude silo otter new fork kit
      | exit 0 |
    * no claude call was made

  Scenario: On of a new fork with no session fails and makes no claude call
    * > dude silo otter new fork kit
      | exit 0 |
    * > dude silo otter ⑂ kit on
      | failed: no session: otter ⑂ kit |
      | exit 1 |
    * no claude call was made

  Scenario: A new fork of two cores gets a row in each core
    * > dude silos -forks new fork kit
      | made: otter ⑂ kit |
      | made: lark ⑂ kit |
      | exit 0 |
    * the roster row of "otter ⑂ kit" is
      | dom    | fig         |
      | parent | otter       |
      | fork   | kit         |
    * the roster row of "lark ⑂ kit" is
      | dom    | fig        |
      | parent | lark       |
      | fork   | kit        |
    * the Locals of "fig/.claude/silos/otter/CLAUDE.local.md" are
      | - dew: $HOME/fig/.claude/silos/otter/CLAUDE.local.dew.md |
      | - fog: $HOME/fig/.claude/silos/otter/CLAUDE.local.fog.md |
      | - kit: $HOME/fig/.claude/silos/otter/CLAUDE.local.kit.md |
    * the Locals of "fig/.claude/silos/lark/CLAUDE.local.md" are
      | - dew: $HOME/fig/.claude/silos/lark/CLAUDE.local.dew.md |
      | - kit: $HOME/fig/.claude/silos/lark/CLAUDE.local.kit.md |

  Scenario: A new fork of a core and a fork makes a row in the core only
    * > dude silos silo lark silo lark ⑂ dew new fork kit
      | made: lark ⑂ kit |
      | failed: lark ⑂ dew is a fork |
      | exit 1 |
    * the Locals of "fig/.claude/silos/lark/CLAUDE.local.md" are
      | - dew: $HOME/fig/.claude/silos/lark/CLAUDE.local.dew.md |
      | - kit: $HOME/fig/.claude/silos/lark/CLAUDE.local.kit.md |

  Scenario: A fork named by silo shows struck in the set print
    * > dude silos silo lark silo lark ⑂ dew new fork kit
      | ~lark ⑂ dew |
      | made: lark ⑂ kit |
      | failed: lark ⑂ dew is a fork |
      | exit 1 |

  Scenario: A silo named without a fork word does not show its gone forks
    * > dude silos silo lark
      | lark |
      | (lark ⑂ dew) |
      | exit 0 |

  Scenario: A new fork of a dom gets a row in each core of the dom
    * > dude dom fig new fork kit
      | made: otter ⑂ kit |
      | made: lark ⑂ kit |
      | exit 0 |
    * the roster row of "otter ⑂ kit" is
      | dom    | fig         |
      | parent | otter       |
      | fork   | kit         |
    * the roster row of "lark ⑂ kit" is
      | dom    | fig        |
      | parent | lark       |
      | fork   | kit        |
    * the Locals of "fig/.claude/silos/lark/CLAUDE.local.md" are
      | - dew: $HOME/fig/.claude/silos/lark/CLAUDE.local.dew.md |
      | - kit: $HOME/fig/.claude/silos/lark/CLAUDE.local.kit.md |
