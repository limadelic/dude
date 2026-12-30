@roster:removedlive
Feature: Off and rm keep a dude with no roster row in the list

  Scenario: An off dude with no row shows plain beside the removed one
    * > dude off dude
      """
      dude is dude1 now
      off: dude
      """
    * > dude ls
      """
        1  dude
        ~2  dude1
      """

  Scenario: A removed dude with no row shows struck beside the other
    * > dude rm dude
      """
      dude is dude1 now
      removed: dude
      """
    * > dude ls
      """
        ~1  dude
        ~2  dude1
      """

  @roster:nodomlive
  Scenario: An off dude with no row shows plain and comes back on
    * > dude off wren
      | off: wren |
    * > dude ls
      """
        1  wren
      """
    * > dude wren on
      | on: wren |
