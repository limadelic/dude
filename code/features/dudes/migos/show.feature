@roster:migos @dude:wren
Feature: Migos show
  Migos prints the list of migos.

  Rule: Migos alone prints your own list

    Scenario: Migos prints the list of the caller
      * > dude migos
        """
        kite
        """

  Rule: A name before migos is the owner

    Scenario: The owner before migos shows its list
      * > dude otter migos set kite wren
      * > dude otter migos
        """
        kite
        wren
        """
      * > dude migos
        """
        kite
        """

    Scenario: An empty list of another owner says what to type
      * > dude kite migos
        """
        no migos, type: dude kite migos set NAME NAME
        """

  Rule: With no list it says what to type

    @roster:migos @dude:otter
    Scenario: Migos with no list says what to type
      * > dude migos
        """
        no migos, type: dude migos set NAME NAME
        """

  Rule: A wrong owner is refused

    Scenario: Two owners are refused
      * > dude otter wren migos
        """
        that means more than one dude: name one
        """

    Scenario: A set of dudes before migos is refused
      * > dude solos migos
        """
        that means more than one dude: name one
        """

    Scenario: A don before migos is refused
      * > dude don otter migos
        """
        that means more than one dude: name one
        """

    Scenario: A minus name before migos is refused
      * > dude -@ otter migos
        """
        that means more than one dude: name one
        """

    Scenario: A dom with more than one dude is refused
      * > dude dom dude migos
        """
        that means more than one dude: name one
        """

    @roster:migos @dude:otter
    Scenario: Migos of a dude that does not exist says so
      * > dude @gecko migos
        """
        no dude named gecko
        """

    @roster:migos @dude:otter
    Scenario: Migos of a removed dude says how to bring it back
      * > dude wren rm
        """
        removed: wren
        """
      * > dude wren migos
        """
        wren is removed, bring it back with: dude wren on
        """
