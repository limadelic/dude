@roster:handmade
Feature: A removed name is not taken over from a folder of other files, and a live dude answers to his name

  Background:
    Given in the folder "fig"
    * the job "7f1a2b60" of session "7f1a2b60-3000-4000-8000-000000003000" has these keys
      | key  | value |
      | name | dude  |

  Scenario: A removed dude with no home keeps the folder of other files, and new refuses his name
    * the home file "fig/.claude/dudes/dude/CLAUDE.md" says "mine"
    * > dude rm dude
      | removed: dude |
      | exit 0 |
    * > dude new dude
      | failed: dude is there already |
      | exit 1 |
    * the home file "fig/.claude/dudes/dude/CLAUDE.md" reads "mine"
    * the roster row of "dude" has no "home"

  Scenario: A live dude with a removed name answers to his own name
    * > dude rm dude
      | removed: dude |
    * the claude job "9c2d3e4f" named "dude" with session "9c2d3e4f-3000-4000-8000-000000009000" is live
    * > dude dude off
      | off: dude |
      | exit 0 |
    * the off.json has the silo "dude"
