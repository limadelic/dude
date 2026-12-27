@roster:figforks
Feature: No dude command takes an option

  Scenario Outline: A word with dashes gives the usage and sends nothing, for <words>
    * > dude <words>
      """
      Usage: dude FILTERS [COMMAND]
      """

    Examples:
      | words          |
      | --help         |
      | --version      |
      | -h             |
      | dudes --help   |
      | ls --help      |
      | dew --help     |
      | cores --help   |
      | on --help      |
      | rm --help      |
      | ls --limit 3    |
