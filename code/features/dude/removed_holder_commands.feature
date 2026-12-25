@roster:removedfree
Feature: A live holder of a removed name is the target of the commands that name it

  Background:
    Given in the folder "fig"
    * the job "7f1a2b60" of session "7f1a2b60-3000-4000-8000-000000003000" has these keys
      | key  | value |
      | name | dude  |
    * > dude rm dude
      | removed: dude |
      | exit 0 |
    * the parked silo "dude" is in off.json at "fig" with id "7f1a2b60-3000-4000-8000-000000003000"
    * the job "9c2d3e4f" of session "9c2d3e4f-3000-4000-8000-000000009000" has these keys
      | key  | value |
      | name | dude  |
    * the claude job "9c2d3e4f" named "dude" with session "9c2d3e4f-3000-4000-8000-000000009000" is live
    * the transcript of session "9c2d3e4f-3000-4000-8000-000000009000" exists
    * the claude job "9c2d3e4f" runs in the folder "$HOME/fig"

  Scenario: rm of another dude leaves the removed dude alone
    * the claude job "5c6d7e8f" named "lime.birch" with session "5c6d7e8f-3000-4000-8000-000000005000" is live
    * > dude rm lime.birch
      | removed: lime.birch |
      | exit 0 |
    * the off.json has the silo "dude"
    * the off.json has no silo "dude1"
    * the parked silo "dude" is in off.json at "fig" with id "7f1a2b60-3000-4000-8000-000000003000"

  Scenario: color paints the live holder and the removed dude keeps his row
    * > dude dude color red
      | exit 0 |
    * the roster row of "dude1" has "id" set to "7f1a2b60-3000-4000-8000-000000003000"

  Scenario: off stops the live holder and the removed dude keeps his row
    * > dude dude off
      | exit 0 |
    * the roster row of "dude1" has "id" set to "7f1a2b60-3000-4000-8000-000000003000"

  Scenario: a message reaches the live holder and the removed dude keeps his row
    * > dude silo dude hi there
      | exit 0 |
    * the roster row of "dude1" has "id" set to "7f1a2b60-3000-4000-8000-000000003000"

  Scenario: a fork of the live holder is made and the removed dude keeps his row
    * > dude silo dude new fork feat
      | made: dude ⑂ feat |
      | exit 0 |
    * the roster row of "dude1" has "id" set to "7f1a2b60-3000-4000-8000-000000003000"

  Scenario: mv moves the live holder and the removed dude keeps his row
    * > dude silo dude mv dude5
      | exit 0 |
    * the roster row of "dude1" has "id" set to "7f1a2b60-3000-4000-8000-000000003000"
