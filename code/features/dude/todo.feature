@roster:roled
Feature: Dude todo prints the todo lines of a fork named alone

  Scenario: A fork named alone prints its name and its todo lines, not its rules
    * > dude dom fig fork sprig todo
      | exit 0 |
    * the screen shows
      """
      wren ⑂ sprig

      - water the sprouts
      - call the yard
      """
