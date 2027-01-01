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

  @dude:otter
  Scenario: Migos of a dude that does not exist says so
    * > dude @gecko migos
      """
      no dude named gecko
      """

  @dude:otter
  Scenario: Migos of a removed dude says how to bring it back
    * > dude wren rm
      """
      removed: wren
      """
    * > dude wren migos
      """
      wren is removed, bring it back with: dude wren on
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
  Scenario: A word that does not run for migos is refused before any migo
    * > dude migos set kite
    * > dude migos grow
      """
      grow does not run for migos, type: dude migos todo
      """

  @dude:otter
  Scenario: A set of dudes after migos is refused before any migo
    * > dude migos set kite
    * > dude migos all
      """
      all does not run for migos, type: dude migos todo
      """

  @dude:otter
  Scenario: A dom after migos is refused before any migo
    * > dude migos set kite
    * > dude migos dom reef todo
      """
      dom reef todo does not run for migos, type: dude migos todo
      """

  @dude:otter
  Scenario: A name after migos is refused before any migo
    * > dude migos set kite
    * > dude migos @kite todo
      """
      @kite todo does not run for migos, type: dude migos todo
      """

  @dude:otter
  Scenario: The list command after migos is refused before any migo
    * > dude migos set kite
    * > dude migos ls
      """
      ls does not run for migos, type: dude migos todo
      """

  @dude:otter
  Scenario: Extra words after todo are refused before any migo
    * > dude migos set kite
    * > dude migos todo extra words
      """
      todo extra words does not run for migos, type: dude migos todo
      """

  @dude:otter
  Scenario: A plan for the migos prints the name and the text of each one that has it
    * > dude migos set wren kite
    * > dude migos plan x
      """
      kite
      # X

      The kite has **one wing**.
      """

  @dude:otter
  Scenario: A plan for the migos with two ids prints the usage line
    * > dude migos set wren kite
    * > dude migos plan x y
      | Usage: dude FILTERS [COMMAND] |

  @dude:otter
  Scenario: A plan for the migos with no id prints the usage line
    * > dude migos set wren kite
    * > dude migos plan
      | Usage: dude FILTERS [COMMAND] |

  @dude:otter
  Scenario: A plan that no migo has names no plan
    * > dude migos set wren kite
    * > dude migos plan y
      """
      no plan named y
      """

  @dude:otter
  Scenario: Color runs for each migo in the typed order
    * > dude migos set wren kite
    * > dude migos color green
      """
      wren has no session
      🎳 dude
        ~wren
      kite has no session
      🎳 dude
        ~kite
      """

  @dude:otter
  Scenario: Timeout runs for each migo in the typed order
    * > dude migos set wren kite
    * > dude migos timeout 3
      """
      3 wren
      3 kite
      """

  @dude:otter
  Scenario: Color with no word names each migo above its answer
    * > dude migos set wren kite
    * > dude migos color
      """
      wren
      0 dudes
      kite
      0 dudes
      """

  @dude:otter
  Scenario: Timeout with no word names each migo above its answer
    * > dude migos set wren kite
    * > dude migos timeout
      """
      wren
      5 default
      kite
      5 default
      """

  @dude:otter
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
