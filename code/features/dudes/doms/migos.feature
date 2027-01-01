@roster:migos
Feature: Migos are the dudes a dude keeps at hand, shown and set by name

  @dude:otter
  Scenario: Set three migos, then show them in the typed order
    * > dude migos set kite wren bay.reed
    * > dude migos
      """
      kite
      wren
      bay.reed
      """

  @dude:otter
  Scenario: A name that has a fork is still that dude
    * > dude migos set kite wren
    * > dude migos
      """
      kite
      wren
      """

  @dude:otter
  Scenario: The last part of a name shows as the full name
    * > dude migos set reed
    * > dude migos
      """
      bay.reed
      """

  @dude:otter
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

  @dude:otter
  Scenario: A name typed two times is there one time
    * > dude migos set wren wren
    * > dude migos
      """
      wren
      """

  @dude:otter
  Scenario: A dude cannot be its own migo
    * > dude migos set otter
      """
      otter cannot be its own migo
      """

  @dude:otter
  Scenario: Set with no name makes the list empty
    * > dude migos set kite
    * > dude migos set
    * > dude migos
      """
      no migos, type: dude migos set NAME NAME
      """

  @dude:otter
  Scenario: Migos with no list says what to type
    * > dude migos
      """
      no migos, type: dude migos set NAME NAME
      """

  @dude:wren
  Scenario: The list of one dude is not the list of another
    * > dude migos
      """
      kite
      """

  Scenario: The plain shell keeps its own list
    * > dude migos set otter kite
    * > dude migos
      """
      otter
      kite
      """

  @dude:otter
  Scenario: The word migos is no name for a new dude
    * > dude new migos
      """
      migos is a command, use @migos
      """

  @dude:otter
  Scenario: Todo runs for each migo in the typed order
    * > dude migos set wren kite
    * > dude migos todo
      """
      wren
      no todos
      kite
      1  feed the gulls
      """

  @dude:otter
  Scenario: Todos runs for each migo in the typed order
    * > dude migos set wren kite
    * > dude migos todos
      """
      wren
      no todos
      kite
      1  feed the gulls
      """

  Scenario: Todos in a plain shell runs for each migo
    * > dude migos set kite wren
    * > dude migos todos
      """
      kite
      1  feed the gulls
      wren
      no todos
      """

  @dude:otter
  Scenario: A word that is no command is refused before any migo
    * > dude migos set kite
    * > dude migos grow
      """
      grow is no command, type: dude migos todo
      """
