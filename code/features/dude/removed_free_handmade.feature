@roster:handmade
Feature: The name of a removed session made by hand is free

  Background:
    Given in the folder "fig"
    * the job "7f1a2b60" of session "7f1a2b60-3000-4000-8000-000000003000" has these keys
      | key  | value |
      | name | dude  |

  Scenario: Rm dude, then new makes dude, and -rm dude brings the removed session back as dude1
    * > dude rm dude
      | removed: dude |
      | exit 0 |
    * > dude new
      | made: dude |
      | exit 0 |
    * > dude -rm dude
      | back: dude1 |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b60 |
      | rm 7f1a2b60 |
      | --bg --name dude --settings {"hooks":{"SessionStart":[{"hooks":[{"type":"command","command":"DUDE home_file $HOME/fig/.claude/dudes/dude/CLAUDE.md"},{"type":"command","command":"DUDE home_file $HOME/fig/.claude/dudes/dude/CLAUDE.local.md"}]}]}} --dangerously-skip-permissions Say your name and your job in one line. |
      | --bg --name dude1 --resume 7f1a2b60-3000-4000-8000-000000003000 |

  Scenario: Rm dude and -rm dude with no new one brings him back as dude
    * > dude rm dude
      | removed: dude |
    * > dude -rm dude
      | back: dude |
      | exit 0 |

  Scenario: Rm, new, rm, new keeps both removed dudes, and both come back
    * > dude rm dude
    * > dude new
      | made: dude |
    * > dude rm dude
      | removed: dude |
    * > dude new
      | made: dude |
    * > dude -rm dude
      | back: dude2 |
      | exit 0 |
    * > dude -rm dude
      | back: dude1 |
      | exit 0 |

  Scenario: Dude new dude with dude off is still refused
    * > dude dude off
      | off: dude |
    * > dude new dude
      | failed: dude is there already |
      | exit 1 |
    * the off.json has the silo "dude"

  Scenario: Mv to the name of a removed dude is still refused
    * > dude rm dude
      | removed: dude |
    * > dude dude.code mv dude
      | failed: dude is there already |
      | exit 1 |
