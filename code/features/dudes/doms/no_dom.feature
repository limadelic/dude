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
