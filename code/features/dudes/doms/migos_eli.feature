@roster:migoeli
Feature: A dude named like a command word owns its migos

  Scenario: A dude named eli with no migos says what to type
    * > dude eli migos
      """
      no migos, type: dude eli migos set NAME NAME
      """

  Scenario: A dude named eli sets migos with a dotted name and shows them
    * > dude eli migos set kite.kent wren
    * > dude eli migos
      """
      kite.kent
      wren
      """

  Scenario: A dude named eli runs todo for each migo under its name
    * > dude eli migos set kite.kent wren
    * > dude eli migos todo
      """
      kite.kent
      no todos
      wren
      no todos
      """

  Scenario: A plain shell with no dude named dude refuses migos set
    * > dude migos set kite.kent wren
      """
      no dude named dude
      """

  Scenario: A dude named eli refuses rm for migos and keeps both
    * > dude eli migos set kite.kent wren
    * > dude eli migos rm
      """
      rm does not run for migos, type: dude migos todo
      """
    * > dude eli migos
      """
      kite.kent
      wren
      """
