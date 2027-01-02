Feature: Set

  Rule: A set keeps the typed order

    @roster:migos @dude:otter
    Scenario: Set three migos, then show them in the typed order
      * > dude migos set kite wren bay.reed
      * > dude migos
        """
        kite
        wren
        bay.reed
        """

  Rule: A dude is one time in the list, by its full name

    @roster:migos @dude:otter
    Scenario: A name that has a fork is still that dude
      * > dude migos set kite wren
      * > dude migos
        """
        kite
        wren
        """

    @roster:migos @dude:otter
    Scenario: The last part of a name shows as the full name
      * > dude migos set reed
      * > dude migos
        """
        bay.reed
        """

    @roster:migos @dude:otter
    Scenario: A name typed two times is there one time
      * > dude migos set wren wren
      * > dude migos
        """
        wren
        """

  Rule: Each dude has its own list

    @roster:migos @dude:wren
    Scenario: The list of one dude is not the list of another
      * > dude migos
        """
        kite
        """

    @roster:migos
    Scenario: The plain shell keeps its own list
      * > dude migos set otter kite
      * > dude migos
        """
        otter
        kite
        """

  Rule: The list follows its dudes

    @roster:migos @dude:otter
    Scenario: A migo that is renamed is renamed in the list
      * > dude migos set wren kite
      * > dude kite mv robin
        | kite is robin now |
      * > dude migos
        """
        wren
        robin
        """

    @roster:migos @dude:otter
    Scenario: A migo that is removed goes out of the list
      * > dude migos set wren kite
      * > dude kite rm
        | removed: kite |
      * > dude migos
        """
        wren
        """

    @roster:migos @dude:otter
    Scenario: A migo that is off stays in the list
      * > dude migos set wren kite
      * > dude kite on
        | on: kite |
      * > dude kite off
        | off: kite |
      * > dude migos
        """
        wren
        kite
        """

    @roster:migos @dude:otter
    Scenario: A dude that comes back keeps only the migos that are still there
      * > dude migos set kite wren
      * > dude otter rm
        | removed: otter |
      * > dude wren rm
        | removed: wren |
      * > dude on
        | back: otter |
      * > dude migos
        """
        kite
        """

  Rule: A dude named like a command word has migos too

    @roster:migoeli
    Scenario: A dude named eli with no migos says what to type
      * > dude eli migos
        """
        no migos, type: dude eli migos set NAME NAME
        """

    @roster:migoeli
    Scenario: A dude named eli sets migos with a dotted name and shows them
      * > dude eli migos set kite.kent wren
      * > dude eli migos
        """
        kite.kent
        wren
        """

  Rule: With no list it says what to type

    @roster:migos @dude:otter
    Scenario: Migos with no list says what to type
      * > dude migos
        """
        no migos, type: dude migos set NAME NAME
        """

    @roster:migos @dude:otter
    Scenario: Set with no name makes the list empty
      * > dude migos set kite
      * > dude migos set
      * > dude migos
        """
        no migos, type: dude migos set NAME NAME
        """

  Rule: Migos that can not be are refused

    @roster:migos @dude:otter
    Scenario: A name that is no dude is refused and the old list stays
      * > dude migos set kite
      * > dude migos set gecko
        """
        no dude named gecko
        """
      * > dude migos
        """
        kite
        """

    @roster:migos @dude:otter
    Scenario: A dude cannot be its own migo
      * > dude migos set otter
        """
        otter cannot be its own migo
        """

    @roster:migos @dude:otter
    Scenario: The word migos is no name for a new dude
      * > dude new migos
        """
        migos is a command, use @migos
        """

    @roster:migoeli
    Scenario: A plain shell with no dude named dude refuses migos set
      * > dude migos set kite.kent wren
        """
        no dude named dude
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
