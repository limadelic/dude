@roster:figforks
Feature: A help flag after a command word prints the help of that word

  Scenario Outline: The help flag prints the help line and sends nothing
    * > dude <word> --help
    * the screen shows
      """
      dude <usage>  # <line>
      """
    * the exit is 0
    * no dude got a message

    Examples:
      | word  | usage             | line                               |
      | cores | cores [COMMAND]   | List the core dudes                |
      | on    | [NAME] on         | Bring a dude back with his session |
      | rm    | NAME rm           | Take a dude out                    |
