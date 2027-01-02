Feature: A session made by hand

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
    Scenario: Color colors a session made by hand
      * > dude wren color red
        """
          wren
        """

    @roster:alone
    Scenario: Rm crosses the session off the list
      * > dude rm dude
        | removed: dude |
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """

  Rule: The default dude made by hand goes off and on

    @roster:handmade
    Scenario: Off with no name stops the default dude
      * > dude off
        | off: dude |
      * > dude dude.code on
        | dude.code is on already |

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
