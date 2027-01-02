Feature: Health

  Rule: A live dude passes the health check

    @roster:livefinch
    Scenario: A live dude passes the health check
      * > dude fig.finch
        | ok state: idle pid 4242 |
        | ok local: ~/fig/CLAUDE.local.md |
        | ok eli |

  Rule: A dom filter with a dude name lists that dude

    @roster:finches
    Scenario: A dom filter with a dude name lists that dude
      * > dude dom fig fig.finch
        """
        🔴 fig
          ~fig.finch
        """

  Rule: A part of a name is no match

    @roster:livefinch
    Scenario: A partial dude name is not a match
      * > dude fig.finc
        """
        no dude named fig.finc, type: dude new fig.finc, or dude help for the commands
        """
