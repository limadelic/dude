@roster:oldroster
Feature: New writes into the old roster file when only that one is there

  Scenario: A new dude goes into the old roster file, next to the solo wren
    * > cd ~/fig
    * > dude new robin
      | made: robin |
    * > dude solos
      | wren |
      | robin |
    * > ls -A ~/.claude
      """
      jobs
      launches
      projects
      """
