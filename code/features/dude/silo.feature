Feature: Silo

  @roster:livefinch
  Scenario: A live silo passes the health check
    * > dude silo fig.finch
      | ok state: idle pid 4242       |
      | ok local: fig/CLAUDE.local.md |
      | ok eli                        |
      | exit 0                        |

  @roster:livefinch
  Scenario: A partial silo name is not a match
    * > dude silo fig.finc
      | exit 1 |

  @roster:finches
  Scenario: An unknown silo name fails
    * > dude silo nobody
      | exit 1 |

  @roster:finches
  Scenario: A dom filter with a silo name lists that silo
    * > dude dom fig silo fig.finch
      | 🔴           | fig       |
      |              | fig.finch |
      | (fig.heron)  |           |
      | (plum.finch) |           |
