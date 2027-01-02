Feature: Claude
  A session that you start by hand with claude is a dude too: off, on, rm and color work on it as on each dude.

  Rule: A session named dude by hand is the default dude

    @roster:handmade
    Scenario: Off with no name stops the default dude
      * > dude off
        """
        off: dude
        """
      * > dude dude.code on
        """
        dude.code is on already
        """

    @roster:handmade
    Scenario: On with no name starts the default dude
      * > dude off
        | off: dude |
      * > dude dude.code off
        | off: dude.code |
      * > dude on
        | on: dude |
      * > dude dude.code off
        | dude.code is off already |

  Rule: A session made by hand is a dude too

    @roster:nodomlive
    Scenario: Rm takes out a session made by hand
      * > dude wren rm
        """
        removed: wren
        """
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """

    @roster:alone
    Scenario: Rm crosses the session off the list
      * > dude rm dude
        | removed: dude |
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """

    @roster:nodomlive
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

    @roster:nodomlive
    Scenario: Off turns off a session made by hand
      * > dude wren off
        """
        off: wren
        """

    @roster:nodomlive
    Scenario: On brings back a session made by hand
      * > dude wren off
        """
        off: wren
        """
      * > dude wren on
        """
        on: wren
        """

    @roster:nodomlive
    Scenario: Color sets the color of a session made by hand
      * > dude wren color red
        """
          wren
        """
