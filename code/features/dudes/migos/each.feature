Feature: Each
  A command after migos runs one time for each migo.

  Rule: A command runs for each migo

    @roster:migos @dude:otter
    Scenario: Todo runs for each migo in the typed order
      * > dude migos set wren kite
      * > dude migos todo
        """
        wren
        no todos
        kite
        1  feed the gulls
        """

    @roster:migos @dude:otter
    Scenario: Todos runs for each migo in the typed order
      * > dude migos set wren kite
      * > dude migos todos
        """
        wren
        no todos
        kite
        1  feed the gulls
        """

    @roster:migos
    Scenario: Todos in a plain shell runs for each migo
      * > dude migos set kite wren
      * > dude migos todos
        """
        kite
        1  feed the gulls
        wren
        no todos
        """

    @roster:migos @dude:otter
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

    @roster:migos @dude:otter
    Scenario: Timeout runs for each migo in the typed order
      * > dude migos set wren kite
      * > dude migos timeout 3
        """
        3 wren
        3 kite
        """

    @roster:migos @dude:otter
    Scenario: Color with no word names each migo above its answer
      * > dude migos set wren kite
      * > dude migos color
        """
        wren
        0 dudes
        kite
        0 dudes
        """

    @roster:migos @dude:otter
    Scenario: Timeout with no word names each migo above its answer
      * > dude migos set wren kite
      * > dude migos timeout
        """
        wren
        5 default
        kite
        5 default
        """

    @roster:migoeli
    Scenario: A dude named eli runs todo for each migo under its name
      * > dude eli migos set kite.kent wren
      * > dude eli migos todo
        """
        kite.kent
        no todos
        wren
        no todos
        """

  Rule: A name before migos runs it for the migos of that dude

    @roster:migos @dude:wren
    Scenario: The owner before migos runs the command for each migo
      * > dude otter migos set wren kite
      * > dude otter migos todo
        """
        wren
        no todos
        kite
        1  feed the gulls
        """

    @roster:migos @dude:wren
    Scenario: The owner before migos runs the timeout for each migo
      * > dude otter migos set wren kite
      * > dude otter migos timeout 3
        """
        3 wren
        3 kite
        """

  Rule: Plan prints the plan of each migo that has it

    @roster:migos @dude:otter
    Scenario: A plan for the migos prints the name and the text of each one that has it
      * > dude migos set wren kite
      * > dude migos plan x
        """
        kite
        # X

        The kite has **one wing**.
        """

    @roster:migos @dude:otter
    Scenario: A plan that no migo has names no plan
      * > dude migos set wren kite
      * > dude migos plan y
        """
        no plan named y
        """

  Rule: A command that changes a dude is refused for the migos

    @roster:migos @dude:otter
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

    @roster:migos @dude:otter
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

    @roster:migos @dude:otter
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

    @roster:migos @dude:otter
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

    @roster:migos @dude:wren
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

    @roster:migos @dude:otter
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

    @roster:migos @dude:otter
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

    @roster:migoeli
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

  Rule: Wrong words after migos are refused

    @roster:migos @dude:otter
    Scenario: A word that does not run for migos is refused before any migo
      * > dude migos set kite
      * > dude migos grow
        """
        grow does not run for migos, type: dude migos todo
        """

    @roster:migos @dude:otter
    Scenario: A set of dudes after migos is refused before any migo
      * > dude migos set kite
      * > dude migos all
        """
        all does not run for migos, type: dude migos todo
        """

    @roster:migos @dude:otter
    Scenario: A dom after migos is refused before any migo
      * > dude migos set kite
      * > dude migos dom reef todo
        """
        dom reef todo does not run for migos, type: dude migos todo
        """

    @roster:migos @dude:otter
    Scenario: A name after migos is refused before any migo
      * > dude migos set kite
      * > dude migos @kite todo
        """
        @kite todo does not run for migos, type: dude migos todo
        """

    @roster:migos @dude:otter
    Scenario: The list command after migos is refused before any migo
      * > dude migos set kite
      * > dude migos ls
        """
        ls does not run for migos, type: dude migos todo
        """

    @roster:migos @dude:otter
    Scenario: Extra words after todo are refused before any migo
      * > dude migos set kite
      * > dude migos todo extra words
        """
        todo extra words does not run for migos, type: dude migos todo
        """

    @roster:migos @dude:otter
    Scenario: A plan for the migos with two words prints the usage line
      * > dude migos set wren kite
      * > dude migos plan x y
        | Usage: dude FILTERS [COMMAND] |

    @roster:migos @dude:otter
    Scenario: A plan for the migos with no id prints the usage line
      * > dude migos set wren kite
      * > dude migos plan
        | Usage: dude FILTERS [COMMAND] |

    @roster:migos @dude:otter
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

    @roster:migos @dude:otter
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

    @roster:migos @dude:otter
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
