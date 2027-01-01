@roster:alone
Feature: Rm crosses a session made by hand off the list

  Scenario: Rm crosses the session off the list
    * > dude rm dude
      | removed: dude |
    * > dude ls
      """
      no dudes yet, start with: dude yolo
      """