@roster:removedfree @claude:trusts_fig
Feature: The name of a removed dude is free, and the removed dude comes back

  Scenario: -rm dude brings the removed dude back as dude1
    * > cd ~/fig
    * > dude rm dude
      | removed: dude |
    * > dude new
      | made: dude |
    * > dude -rm dude
      | back: dude1 |
