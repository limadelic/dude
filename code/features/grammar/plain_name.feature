Feature: A plain name is a dude

  @roster:figforks
  Scenario: A plain name takes a new fork
    * > dude otter new fork kit
      | made: otter ⑂ kit |

  @roster:figforks
  Scenario: A new fork with a taken name fails
    * > dude otter new fork kit
      | made: otter ⑂ kit |
    * > dude otter new fork kit
      | failed: otter ⑂ kit is there already |

  @roster:figforks
  Scenario: A plain name after a dom takes only that name
    * > dude dom fig otter off
      | otter is off already |

  @roster:figforks
  Scenario: A new fork takes another dude's name
    * > dude otter new fork reed
      | made: otter ⑂ reed |

  @roster:figforks
  Scenario: A new fork with the name last takes that dude
    * > dude new fork kit otter
      | made: otter ⑂ kit |

  @roster:forklocal
  Scenario: A new fork writes its local file with its name
    * > dude otter new fork kit
      | made: otter ⑂ kit |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.kit.md
      | # otter ⑂ kit |
