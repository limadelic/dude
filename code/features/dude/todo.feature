@roster:roled
Feature: Dude todo prints the todo lines of the silos in a set

  Scenario: A fork named alone prints its name and its todo lines, not its rules
    * > dude dom fig fork sprig todo
      | exit 0 |
    * the screen shows
      """
      wren ⑂ sprig

      - water the sprouts
      - call the yard
      """

  Scenario: A wide set prints the name and the todo lines of each solo with a todo
    * > dude solos todo
      | exit 0 |
    * the screen shows
      """
      lark

      - sing the high notes
      """

  Scenario: The reverse word order gives the same output
    * > dude todo solos
      | exit 0 |
    * the screen shows
      """
      lark

      - sing the high notes
      """
