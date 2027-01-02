@roster:migos
Feature: Words that change a dude do not run for migos

  @dude:otter
  Scenario: Rm after migos is refused before any migo
    * > dude migos set wren kite
    * > dude migos rm
      """
      rm does not run for migos, type: dude migos todo
      """
    * > dude migos
      """
      wren
      kite
      """
    * > dude wren todo
      """
      wren
      no todos
      """

  @dude:otter
  Scenario: Off after migos is refused before any migo
    * > dude migos set wren kite
    * > dude migos off
      """
      off does not run for migos, type: dude migos todo
      """
    * > dude migos
      """
      wren
      kite
      """

  @dude:otter
  Scenario: Mv after migos is refused before any migo
    * > dude migos set wren kite
    * > dude migos mv robin
      """
      mv robin does not run for migos, type: dude migos todo
      """
    * > dude migos
      """
      wren
      kite
      """

  @dude:otter
  Scenario: New after migos is refused before any migo
    * > dude migos set wren kite
    * > dude migos new robin
      """
      new robin does not run for migos, type: dude migos todo
      """
    * > dude wren todo
      """
      wren
      no todos
      """

  @dude:wren
  Scenario: Rm with an owner before migos is refused before any migo
    * > dude otter migos set wren kite
    * > dude otter migos rm
      """
      rm does not run for migos, type: dude migos todo
      """
    * > dude otter migos
      """
      wren
      kite
      """

  @dude:otter
  Scenario: Minus rm after migos is refused before any migo
    * > dude migos set wren kite
    * > dude migos -rm
      """
      -rm does not run for migos, type: dude migos todo
      """
    * > dude migos
      """
      wren
      kite
      """

  @dude:otter
  Scenario: Migos after migos is refused before any migo
    * > dude migos set wren kite
    * > dude migos migos
      """
      migos does not run for migos, type: dude migos todo
      """
    * > dude migos
      """
      wren
      kite
      """

  @dude:otter
  Scenario: Cat after migos is refused before any migo
    * > dude migos set wren kite
    * > dude migos cat
      """
      cat does not run for migos, type: dude migos todo
      """
    * > dude migos
      """
      wren
      kite
      """

  @dude:otter
  Scenario: Cat with a word after migos is refused before any migo
    * > dude migos set wren kite
    * > dude migos cat todos
      """
      cat todos does not run for migos, type: dude migos todo
      """
    * > dude migos
      """
      wren
      kite
      """

  @dude:otter
  Scenario: An edit by number after migos is refused before any migo
    * > dude migos set wren kite
    * > dude migos todos rm 1
      """
      todos rm 1 does not run for migos, type: dude migos todo
      """
    * > dude migos todos set 1 feed the gulls
      """
      todos set 1 feed the gulls does not run for migos, type: dude migos todo
      """
    * > dude migos
      """
      wren
      kite
      """
