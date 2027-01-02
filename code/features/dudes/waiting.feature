Feature: Waits for its chapter

  Rule: A closed dude folder says what to type

    @roster:finches
    Scenario: A closed ~/.claude says what to type, and that opens it
      * > chmod u-rwx ~/.claude
      * > dude ls
        | no access to ~/.claude, type: chmod u+rwX |
      * > chmod u+rwX ~/.claude
      * > dude ls
        | 🎳 plum |
        | 1  plum |

  Rule: More than one word after a command word is refused

    @roster:sent
    Scenario Outline: More than one word after a command word is sent to dew, for <line>
      * > dude <line>
        """
        “<text>” → sent to dew
        """

      Examples:
        | line                   | text                |
        | dew donny of           | donny of            |

  Rule: All with a filter beside it is refused

    @roster:figforks
    Scenario Outline: All with a filter beside it is refused, for <line>
      * > dude <line>
        """
        all stands alone, try: dude all COMMAND
        """

      Examples:
        | line       |
        | dom fig all off |
        | -all off   |
