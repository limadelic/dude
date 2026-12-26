@roster:tworemoved
Feature: -rm brings back the last of two removed dudes of one name

  Scenario: -rm takes the last removed dude and leaves the other removed
    * > dude ls
      """
        ~dude1
        ~dude2
      """
    * > dude -rm dude
      """
      back: dude2
      """
    * > dude ls
      """
        ~dude1
        dude2
      """
