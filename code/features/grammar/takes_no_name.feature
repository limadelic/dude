@roster:figforks
Feature: A command with subcommands takes no name

  Scenario Outline: A name after <word> is refused
    * > dude <word> dew
      """
      <word> takes no name
      """

    Examples:
      | word       |
      | transcript |

  Scenario Outline: A word that is gone prints the usage, for <words>
    * > dude <words>
      | Usage: dude FILTERS [COMMAND] |

    Examples:
      | words        |
      | dudes        |
      | dudes list   |
      | silos        |
      | walter dudes |

  Scenario Outline: An extra word after <word> prints its usage
    * > dude <word> now
      """
      Usage: dude <word>
      """

    Examples:
      | word    |
      | version |
      | update  |
      | hdd     |
