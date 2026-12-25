@roster:freenew
Feature: New takes a name with @ as a dude, and refuses a bare command word

  Scenario: New with @rm makes the dude rm, never @rm
    Given in the folder "fig"
    * > dude new @rm
      | made: rm |
      | (made: @rm) |
      | exit 0 |
    * > dude ls
      | rm |
      | (@rm) |
      | exit 0 |

  Scenario: New with @walter makes the dude walter, never @walter
    Given in the folder "fig"
    * > dude new @walter
      | made: walter |
      | (@walter) |
      | exit 0 |

  Scenario Outline: New with a bare command word is refused and makes nothing
    Given in the folder "fig"
    * > dude new <word>
      | failed: <word> is a command, use @<word> |
      | exit 1 |
    * no claude call was made
    Examples:
      | word   |
      | rm     |
      | yolo   |
      | ls     |
      | off    |
