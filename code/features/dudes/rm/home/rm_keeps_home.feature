Feature: Rm leaves the home in place when it is not the dude's own

  @roster:ownhome
  Scenario: A home that git tracks stays where it is
    * > git -C ~/fig/.claude/dudes/otter init -q
    * > git -C ~/fig/.claude/dudes/otter add CLAUDE.md
    * > dude otter rm
      | removed: otter |
    * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
      | otter notes |

  @roster:ownshared
  Scenario: A home that another dude shares stays where it is
    * > dude otter rm
      | removed: otter |
    * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
      | otter notes |

  @roster:ownforeign
  Scenario: A home that the dude did not make stays where it is
    * > dude otter rm
      | removed: otter |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.md
      | otter notes |
