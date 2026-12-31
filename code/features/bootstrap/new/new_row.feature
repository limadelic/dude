@roster:freenewbare
Feature: New writes the row of the dude in the roster

  Scenario: A dude with no dom is a solo dude, and its home is its own folder
    * > cd ~/fig
    * > dude new robin
      | made: robin |
    * > dude solos
      | robin |
    * > ls ~/fig/.claude/dudes
      | robin |
