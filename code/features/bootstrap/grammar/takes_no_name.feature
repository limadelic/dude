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

  Scenario Outline: A word that is no dude says what to type, for <words>
    * > dude <words>
      | no dude named <name>, type: dude new <name>, or dude help for the commands |

    Examples:
      | words        | name   |
      | dudes        | dudes  |
      | dudes list   | dudes  |
      | silos        | silos  |
      | walter dudes | walter |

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

  Scenario Outline: All with a filter beside it is refused, for <line>
    * > dude <line>
      """
      all stands alone, try: dude all COMMAND
      """

    Examples:
      | line       |
      | dom fig all off |
      | -all off   |
