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
      | dudes      |

  Scenario: An extra word after a command that takes none prints its usage
    * > dude version now
      """
      Usage: dude version
      """
