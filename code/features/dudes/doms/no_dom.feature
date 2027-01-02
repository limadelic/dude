Feature: A dude with no dom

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
