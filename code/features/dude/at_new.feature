@roster:freenew
Feature: New takes a name with @ as a dude, and refuses a bare command word

  Scenario: New with @rm and @walter makes the dudes
    * > dude new @rm
      | made: rm |
    * > dude new @walter
      | made: walter |
    * > dude ls
      """
      ❔ no dom
        rm
        walter
        ~wren
      """

  Scenario Outline: A bare command word is refused and makes nothing
    * > dude new <word>
      | failed: <word> is a command, use @<word> |
    * > dude ls
      """
      ❔ no dom
        ~wren
      """

    Examples:
      | word |
      | rm   |
      | off  |
      | ls   |
      | yolo |
