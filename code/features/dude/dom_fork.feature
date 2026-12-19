@roster:moving
Feature: Dude dom only reads

  Scenario: A dom with fork and a name shows the usage and moves nothing
    * the sessions are saved
    * > dude dom plum fork wren
      | Usage: |
      | exit 1 |
    * the sessions are unchanged
