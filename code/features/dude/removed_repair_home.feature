@roster:removedfree
Feature: A set-aside takes a free number, past any folder that a name already holds

  Background:
    Given in the folder "fig"
    * the job "7f1a2b60" of session "7f1a2b60-3000-4000-8000-000000003000" has these keys
      | key  | value |
      | name | dude  |

  Scenario: The removed dude is set aside past a folder that dude1 already holds
    * > dude rm dude
      | removed: dude |
      | exit 0 |
    * the home file "fig/.claude/dudes/dude1/CLAUDE.md" says "mine"
    * > dude new
      | dude is dude2 now |
      | made: dude |
      | exit 0 |
    * the home file "fig/.claude/dudes/dude1/CLAUDE.md" reads "mine"
    * the roster row of "dude2" has "was" set to "dude"

  Scenario: A removed dude1 that is set aside takes dude2, not dude11
    * > dude rm dude
      | removed: dude |
    * > dude new
      | dude is dude1 now |
      | made: dude |
    * > dude rm dude
      | removed: dude |
    * > dude new dude1
      | dude1 is dude2 now |
      | made: dude1 |
      | exit 0 |
    * these files are in the home
      | fig/.claude/dudes/dude2/CLAUDE.md |

  Scenario: Two removed dudes both come back, and neither keeps the was of his set-aside
    * > dude rm dude
      | removed: dude |
    * > dude new
      | made: dude |
    * > dude rm dude
      | removed: dude |
    * > dude new
      | made: dude |
    * > dude -rm dude
      | back: dude2 |
      | exit 0 |
    * the roster row of "dude2" has no "was"
    * > dude -rm dude
      | back: dude1 |
      | exit 0 |
    * the roster row of "dude1" has no "was"
