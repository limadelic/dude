@roster:removedfree
Feature: -rm of a name with two removed dudes brings back the last one

  Background:
    Given in the folder "fig"
    * the job "7f1a2b60" of session "7f1a2b60-3000-4000-8000-000000003000" has these keys
      | key  | value |
      | name | dude  |

  Scenario: -rm dude brings back the last removed dude and prints which
    * > dude rm dude
      | removed: dude |
      | exit 0 |
    * the claude job "9c2d3e4f" named "dude" with session "9c2d3e4f-3000-4000-8000-000000009000" is live
    * the transcript of session "9c2d3e4f-3000-4000-8000-000000009000" exists
    * the claude job "9c2d3e4f" runs in the folder "$HOME/fig"
    * > dude rm dude
      | removed: dude |
      | exit 0 |
    * > dude -rm dude
      | back: dude |
      | exit 0 |

