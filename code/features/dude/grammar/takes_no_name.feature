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

  Scenario: An extra word after a command that takes none prints its usage
    * > dude version now
      """
      Usage: dude version
      """
