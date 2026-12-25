Feature: The health check of a dude

  @roster:livefinch
  Scenario: A live dude passes the health check
    * > dude fig.finch
      | ok state: idle pid 4242       |
      | ok local: fig/CLAUDE.local.md |
      | ok eli                        |

  @roster:livefinch
  Scenario: A partial dude name is not a match
    * > dude fig.finc
      | Usage: dude FILTERS [COMMAND] |

  @roster:finches
  Scenario: An unknown dude name fails
    * > dude nobody
      | Usage: dude FILTERS [COMMAND] |

  @roster:finches
  Scenario: A dom filter with a dude name lists that dude
    * > dude dom fig fig.finch
      | 🔴           | fig       |
      |              | fig.finch |
      | (fig.heron)  |           |
      | (plum.finch) |           |
