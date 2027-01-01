@roster:alone
Feature: Rm crosses a session made by hand off the list

  Scenario: Rm crosses the session off the list
    * > dude rm dude
      | removed: dude |
    * > dude ls
      """
      no dudes yet, start with: dude yolo
      """

  Scenario: -rm of a live dude says it is on already
    * > dude -rm
      | dude is on already |

  Scenario: -rm of a live dude by name says it is on already
    * > dude dude -rm
      | dude is on already |