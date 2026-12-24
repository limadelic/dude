@roster:alone
Feature: Rm takes a session made by hand out of the list

  Scenario: Rm takes the session out of the list
    * > dude rm dude
      | removed: dude |
      | exit 0 |
    * > dude ls
      | (dude) |
      | exit 0 |
