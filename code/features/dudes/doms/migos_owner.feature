@roster:migos
Feature: A name before migos is the owner of the list

  @dude:wren
  Scenario: The owner before migos shows its list
    * > dude otter migos set kite wren
    * > dude otter migos
      """
      kite
      wren
      """
    * > dude migos
      """
      kite
      """

  @dude:wren
  Scenario: The owner before migos runs the command for each migo
    * > dude otter migos set wren kite
    * > dude otter migos todo
      """
      wren
      no todos
      kite
      1  feed the gulls
      """

  @dude:wren
  Scenario: The owner before migos runs the timeout for each migo
    * > dude otter migos set wren kite
    * > dude otter migos timeout 3
      """
      3 wren
      3 kite
      """

  @dude:wren
  Scenario: Two owners are refused
    * > dude otter wren migos
      """
      that means more than one dude: name one
      """

  @dude:wren
  Scenario: A set of dudes before migos is refused
    * > dude solos migos
      """
      that means more than one dude: name one
      """

  @dude:wren
  Scenario: A don before migos is refused
    * > dude don otter migos
      """
      that means more than one dude: name one
      """

  @dude:wren
  Scenario: A minus name before migos is refused
    * > dude -@ otter migos
      """
      that means more than one dude: name one
      """

  @dude:wren
  Scenario: A dom with more than one dude is refused
    * > dude dom dude migos
      """
      that means more than one dude: name one
      """

  @dude:wren
  Scenario: An empty list of another owner says what to type
    * > dude kite migos
      """
      no migos, type: dude kite migos set NAME NAME
      """
