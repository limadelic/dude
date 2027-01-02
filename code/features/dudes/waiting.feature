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
