@roster:migos
Feature: The migos follow a dude that is renamed or removed

  @dude:otter
  Scenario: A migo that is renamed is renamed in the list
    * > dude migos set wren kite
    * > dude kite mv robin
      | kite is robin now |
    * > dude migos
      """
      wren
      robin
      """

  @dude:otter
  Scenario: A migo that is removed goes out of the list
    * > dude migos set wren kite
    * > dude kite rm
      | removed: kite |
    * > dude migos
      """
      wren
      """

  @dude:otter
  Scenario: A migo that is off stays in the list
    * > dude migos set wren kite
    * > dude kite on
      | on: kite |
    * > dude kite off
      | off: kite |
    * > dude migos
      """
      wren
      kite
      """
