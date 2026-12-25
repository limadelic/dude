@roster:removedfree
Feature: A removed dude has no holder while his own job is the only job with his name

  Background:
    Given in the folder "fig"
    * the job "7f1a2b60" of session "7f1a2b60-3000-4000-8000-000000003000" has these keys
      | key  | value |
      | name | dude  |

  Scenario: Own job stopped, off, on, message, color, mv and new keep the removed dude out
    * > dude rm dude
      | removed: dude |
      | exit 0 |
    * the claude job "7f1a2b60" named "dude" with session "7f1a2b60-3000-4000-8000-000000003000" is stopped
    * > dude dude off
      | no dude named dude |
      | exit 1 |
    * the off row of "dude" has id "7f1a2b60-3000-4000-8000-000000003000"
    * > dude dude on
      | no dude named dude |
      | exit 1 |
    * > dude silo dude hi there
      | no dude named dude |
      | exit 1 |
    * > dude dude color red
      | no dude named dude |
      | exit 1 |
    * > dude silo dude mv dude5
      | no dude named dude |
      | exit 1 |
    * > dude new dude
      | exit 0 |
    * the roster row of "dude1" has "id" set to "7f1a2b60-3000-4000-8000-000000003000"

  Scenario: Own job working, off, on, message, color and mv keep the removed dude out
    * > dude rm dude
      | removed: dude |
      | exit 0 |
    * the claude job "7f1a2b60" named "dude" with session "7f1a2b60-3000-4000-8000-000000003000" is live
    * the claude job "7f1a2b60" is busy
    * > dude dude off
      | no dude named dude |
      | exit 1 |
    * the off row of "dude" has id "7f1a2b60-3000-4000-8000-000000003000"
    * > dude dude on
      | no dude named dude |
      | exit 1 |
    * > dude silo dude hi there
      | no dude named dude |
      | exit 1 |
    * > dude dude color red
      | no dude named dude |
      | exit 1 |
    * > dude silo dude mv dude5
      | no dude named dude |
      | exit 1 |

  Scenario: A live holder of the name from another session sets the removed dude aside on rm
    * > dude rm dude
      | removed: dude |
      | exit 0 |
    * the parked silo "dude" is in off.json at "fig" with id "7f1a2b60-3000-4000-8000-000000003000"
    * the claude job "9c2d3e4f" named "dude" with session "9c2d3e4f-3000-4000-8000-000000009000" is live
    * the transcript of session "9c2d3e4f-3000-4000-8000-000000009000" exists
    * the claude job "9c2d3e4f" runs in the folder "$HOME/fig"
    * > dude rm dude
      | removed: dude |
      | exit 0 |
    * the off.json has the silo "dude1"
    * the roster row of "dude1" has "id" set to "7f1a2b60-3000-4000-8000-000000003000"


  Scenario: After rm of a live holder, -rm dude1 gives the removed dude his session back
    * > dude rm dude
      | removed: dude |
      | exit 0 |
    * the parked silo "dude" is in off.json at "fig" with id "7f1a2b60-3000-4000-8000-000000003000"
    * the claude job "9c2d3e4f" named "dude" with session "9c2d3e4f-3000-4000-8000-000000009000" is live
    * the transcript of session "9c2d3e4f-3000-4000-8000-000000009000" exists
    * the claude job "9c2d3e4f" runs in the folder "$HOME/fig"
    * > dude rm dude
      | removed: dude |
      | exit 0 |
    * > dude -rm dude1
      | back: dude1 |
      | exit 0 |
    * > dude -rm dude
      | back: dude |
      | exit 0 |
