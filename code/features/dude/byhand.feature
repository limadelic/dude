@roster:nodomlive
Feature: A session made by hand is a dude too

  Scenario: Rm takes out a session made by hand
    * > dude wren rm
      """
      removed: wren
      """
    * > dude ls
      """
        ~wren
      """

  Scenario: -rm brings back a session made by hand
    * > dude wren rm
    * > dude wren -rm
      """
      back: wren
      """
    * > dude ls
      """
        wren
      """
