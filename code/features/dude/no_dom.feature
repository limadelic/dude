Feature: A dude with no dom

  @roster:nodom
  Scenario: Ls lists the dude with no dom and no heading
    * > dude ls
      """
        finch
      """

  @roster:nodomplum
  Scenario: Ls lists the dude with no dom above the doms
    * > dude ls
      """
        finch
      🎳 plum
        otter
      """

  @roster:nodomlive
  Scenario: Ls with no doms lists a live session with no row as a plain list
    * > dude ls
      """
        wren
      """

  @roster:nodomwren
  Scenario: Ls with doms keeps the no dom heading for a live session with no row
    * > dude ls
      """
      ❔ no dom
        wren
      """

  @roster:nodom
  Scenario: Solos lists the dude with no dom
    * > dude solos
      """
        finch
      """

  @roster:nodomstopped
  Scenario: On respawns a stopped dude with no dom
    * > dude finch on
      | on: finch |

  @roster:nodomgone
  Scenario: On resumes a dude with no dom with neither a row in off.json nor a job
    * > dude finch on
      | on: finch |

  @roster:nodom
  Scenario: On after off brings back a dude with no dom
    * > dude finch off
      | off: finch |
    * > dude finch on
      | on: finch |

  @roster:nodom
  Scenario: Rm takes a dude with no dom out and shows it struck
    * > dude finch rm
      | removed: finch |
    * > dude ls finch
      | ~finch |

  @roster:nodom
  Scenario: -rm brings a dude with no dom back
    * > dude finch rm
    * > dude finch -rm
      | back: finch |

  @roster:nodom
  Scenario: Mv with a new name renames a dude with no dom
    * > dude finch mv wren
      | finch is wren now |
    * > dude ls wren
      """
        wren
      """

  @roster:nodomplum
  Scenario: Mv to a dom gives a dude with no dom that dom
    * > dude finch mv plum
      | moved finch: | no dom |
    * > dude dom plum
      """
      🎳 plum
        finch
        otter
      """

  @roster:nodom
  Scenario: Color paints a dude with no dom
    * > dude finch color green
      | finch | green |
    * > dude ls finch
      | finch | green |
