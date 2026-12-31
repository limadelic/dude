@roster:ownhome
Feature: Rm moves the home of a dude it made out of the way

  Scenario: The home of the dude goes away and comes back with dude -rm
    * > dude otter rm
      | removed: otter |
    * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
      | No such file or directory |
    * > dude -rm otter
      | back: otter |
    * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
      | otter notes |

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
