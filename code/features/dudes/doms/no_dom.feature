Feature: A dude with no dom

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
