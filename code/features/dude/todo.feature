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

  Scenario: A fork of a solo prints its own todo lines, not the todo of its solo
    * > dude solos forks todo
      | exit 0 |
    * the screen shows
      """
      lark ⑂ trill

      - hum the scales
      wren ⑂ sprig

      - water the sprouts
      - call the yard
      """

  Scenario: A silo with no local prints nothing
    * > dude silo fig.dash todo
      | exit 0 |
    * the screen shows
      """
      """

  Scenario Outline: A silo local prints only the section that the verb names
    * > dude silo lark <verb>
      | exit 0 |
    * the screen shows
      """
      lark

      <line>
      """
    Examples:
      | verb  | line                     |
      | riley | - keep the choir in tune |
      | todo  | - sing the high notes    |
      | rules | - sing it loud           |
      | plans | - book the hall          |

  Scenario: A word after a fork that is no section verb is a message to the fork
    * > dude dom fig fork sprig notes
      | sent to wren ⑂ sprig |
      | exit 0 |
    * these silos got a message
      | wren ⑂ sprig | notes |
