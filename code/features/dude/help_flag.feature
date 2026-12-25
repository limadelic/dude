@roster:figforks
Feature: A help flag after a command word prints the help of that word

  Scenario Outline: The help flag prints the help line
    * > dude <word> --help
      | dude <usage>  # <line> |

    Examples:
      | word  | usage             | line                               |
      | cores | cores [COMMAND]   | List the core dudes                |
      | on    | [NAME] on         | Bring a dude back with his session |
      | rm    | NAME rm           | Take a dude out                    |
