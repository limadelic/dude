@roster:nodomlive
Feature: A session made by hand is a dude too

  Scenario: Rm takes out a session made by hand
    * > dude wren rm
      """
      removed: wren
      """
    * > dude ls
      """
      no dudes yet, start with: dude yolo
      """

  Scenario: -rm brings back a session made by hand
    * > dude wren rm
      """
      removed: wren
      """
    * > dude wren -rm
      """
      back: wren
      """
    * > dude ls
      """
        1  wren
      """

  Scenario: Off turns off a session made by hand
    * > dude wren off
      """
      off: wren
      """

  Scenario: On brings back a session made by hand
    * > dude wren off
      """
      off: wren
      """
    * > dude wren on
      """
      on: wren
      """

  Scenario: Color colors a session made by hand
    * > dude wren color red
      """
        wren
      """
