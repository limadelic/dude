@roster:roled
Feature: Dude todo prints the todo lines of the dudes in a set

  Scenario: A fork named alone prints its name and its todo lines, not its rules
    * > dude dom fig fork sprig todo
      | exit 0 |
    * the screen shows
      """
      wren ⑂ sprig
      - water the sprouts
      - call the yard
      """

  Scenario: Todos is the same word as todo
    * > dude dom fig fork sprig todos
      | exit 0 |
    * the screen shows
      """
      wren ⑂ sprig
      - water the sprouts
      - call the yard
      """
    * no claude call was made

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

  Scenario: A dude with no local prints no todos
    * > dude fig.dash todo
      | exit 0 |
    * the screen shows
      """
      fig.dash
      no todos
      """

  Scenario: A dom with no todo in any dude prints one line
    * > dude dom rec todos
      | exit 0 |
    * the screen shows
      """
      no todos
      """

  Scenario Outline: A dude local prints only the section that the verb names
    * > dude lark <verb>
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
    * these dudes got a message
      | wren ⑂ sprig | notes |

  Scenario Outline: Todos of one dude print in the shell and call no claude
    * > dude <words>
      | exit 0 |
    * the screen shows
      """
      <name>
      <line>
      """
    * no claude call was made
    Examples:
      | words      | name         | line                 |
      | lark todos | lark         | - sing the high notes |
      | todos lark | lark         | - sing the high notes |
      | todo @lark | lark         | - sing the high notes |
      | dash todos | fig.dash     | no todos             |
      | trill todo | lark ⑂ trill | - hum the scales     |

  Scenario Outline: The word cat before a section prints it and sends nothing
    * > dude <words>
      | exit 0 |
    * the screen shows
      """
      lark
      <line>
      """
    * no claude call was made
    Examples:
      | words          | line                     |
      | lark cat todos | - sing the high notes    |
      | lark cat todo  | - sing the high notes    |
      | cat todos lark | - sing the high notes    |
      | cat todo lark  | - sing the high notes    |
      | cat lark todos | - sing the high notes    |
      | lark cat riley | - keep the choir in tune |
      | cat rules lark | - sing it loud           |

  Scenario Outline: Todos of a dude print and send nothing, live, busy or off
    Given the claude job "7f1a2b3c" named "lark" with session "7f1a2b3c-0310-4000-8000-000000000310" is <up>
    * the claude job "7f1a2b3c" is <state>
    * > dude lark todos
      | exit 0 |
    * the screen shows
      """
      lark
      - sing the high notes
      """
    * no claude call was made
    Examples:
      | up      | state |
      | live    | idle  |
      | live    | busy  |
      | stopped | idle  |
