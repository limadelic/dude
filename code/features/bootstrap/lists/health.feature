Feature: The health check of a dude

  @roster:livefinch
  Scenario: A live dude passes the health check
    * > dude fig.finch
      | ok state: idle pid 4242 |
      | ok local: ~/fig/CLAUDE.local.md |
      | ok eli |

  @roster:livefinch
  Scenario: A partial dude name is not a match
    * > dude fig.finc
      | no dude named fig.finc, type: dude new fig.finc, or dude help for the commands |

  @roster:finches
  Scenario: An unknown dude name fails
    * > dude nobody
      | no dude named nobody, type: dude new nobody, or dude help for the commands |

  @roster:finches
  Scenario: A dom filter with a dude name lists that dude
    * > dude dom fig fig.finch
      """
      🔴 fig
        ~fig.finch
      """
