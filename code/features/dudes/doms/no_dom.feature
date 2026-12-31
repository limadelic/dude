Feature: A dude with no dom

  @roster:nodom
  Scenario: Ls lists the dude with no dom and no heading
    * > dude ls
      """
        1  finch
      """

  @roster:nodomboth @off:heron
  Scenario: Ls lists the dudes with no dom under the no dom heading, last
    * > dude ls
      """
      🎳 plum
        1  otter
      ❔ no dom
        2  finch
        3  heron
      """

  @roster:nodomlive
  Scenario: Ls with no doms lists a live session with no row as a plain list
    * > dude ls
      """
        1  wren
      """

  @roster:nodomwren
  Scenario: Ls with doms keeps the no dom heading for a live session with no row
    * > dude ls
      """
      ❔ no dom
        1  wren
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
  Scenario: On resumes a dude with no dom with no off row and no job
    * > dude ls finch
      | finch |
    * > dude finch on
      | on: finch |
    * > dude ls finch
      | finch |

  @roster:nodom
  Scenario: On after off brings back a dude with no dom
    * > dude finch off
      | off: finch |
    * > dude finch on
      | on: finch |

  @roster:nodom
  Scenario: Rm takes a dude with no dom out and shows nothing
    * > dude finch rm
      | removed: finch |
    * > dude ls finch
      """
      no dudes yet, start with: dude yolo
      """

  @roster:nodom
  Scenario: -rm brings a dude with no dom back
    * > dude finch rm
      | removed: finch |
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
      | moved finch: no dom → 🎳 plum |
    * > dude dom plum
      """
      🎳 plum
        finch
        otter
      """
