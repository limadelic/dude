Feature: Home

  Rule: Rm moves the home of its dude away, and -rm brings it back

    @roster:ownhome
    Scenario: The home of the dude goes away and comes back with dude -rm
      * > dude otter rm
        | removed: otter |
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
        | No such file or directory |
      * > dude -rm otter
        | back: otter |
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
        | otter notes |

    @roster:ownhome
    Scenario: The list shows the dude, ls rm takes its home away and dude -rm brings it back
      * > dude ls
        | 1  otter |
      * > dude ls rm 1
        | removed: otter |
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
        | No such file or directory |
      * > dude -rm otter
        | back: otter |
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
        | otter notes |

  Rule: Rm leaves a home in place when it is not the dude's own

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
