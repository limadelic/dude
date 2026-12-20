@roster:finches
Feature: Dude dom only reads

  Scenario: A dom with fork and a name that is no fork fails and moves nothing
    * the sessions are saved
    * > dude dom plum fork wren
      | no fork named wren |
      | exit 1             |
    * the sessions are unchanged
