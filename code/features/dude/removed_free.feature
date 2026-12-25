@roster:removedfree
Feature: The name of a removed dude is free, and the removed dude comes back under the name he has

  Background:
    Given in the folder "fig"
    * the job "7f1a2b60" of session "7f1a2b60-3000-4000-8000-000000003000" has these keys
      | key  | value |
      | name | dude  |

  Scenario: Rm dude, then new makes dude and sets the removed one aside as dude1
    * > dude rm dude
      | removed: dude |
      | exit 0 |
    * > dude new
      | made: dude |
      | exit 0 |
    * > dude ls
      | dude |
      | dude1 |
    * these files are in the home
      | fig/.claude/dudes/dude/CLAUDE.md |
      | fig/.claude/dudes/dude1/CLAUDE.md |

  Scenario: -rm dude brings the removed dude back as dude1, on his old session and home
    * > dude rm dude
      | removed: dude |
    * > dude new
      | made: dude |
    * > dude -rm dude
      | back: dude1 |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b60 |
      | rm 7f1a2b60 |
      | --bg --name dude --settings {"hooks":{"SessionStart":[{"hooks":[{"type":"command","command":"DUDE home_file $HOME/fig/.claude/dudes/dude/CLAUDE.md"},{"type":"command","command":"DUDE home_file $HOME/fig/.claude/dudes/dude/CLAUDE.local.md"}]}]}} --dangerously-skip-permissions Say your name and your job in one line. |
      | --bg --name dude1 --resume 7f1a2b60-3000-4000-8000-000000003000 |

  Scenario: A removed dude with a fork keeps the fork under his new name
    * > dude rm dude
      | removed: dude |
    * > dude new
      | made: dude |
    * the roster row of "dude1 ⑂ feat" is
      | id     | 7f1a2b62-3000-4000-8000-000000003002 |
      | type   | solo |
      | parent | dude1 |
      | fork   | feat |

  Scenario: A live session renamed to dude takes the name and the removed dude is set aside as dude1
    * > dude rm dude
      | removed: dude |
    * the job "7f1a2b61" of session "7f1a2b61-3000-4000-8000-000000003001" has these keys
      | key  | value |
      | name | dude  |
    * > dude ls
      | dude |
    * > dude -rm dude
      | back: dude1 |
      | exit 0 |
