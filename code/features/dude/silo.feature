Feature: Silo

  @roster:livekent
  Scenario: A live silo passes the health check
    * > dude silo rec.kent
      | ok state: idle pid 4242 |
      | ok local: rec/CLAUDE.local.md |
      | ok eli |
      | exit 0 |

  @roster:livekent
  Scenario: A partial silo name is not a match
    * > dude silo rec.ken
      | exit 1 |

  @roster:kents
  Scenario: An unknown silo name fails
    * > dude silo nobody
      | exit 1 |

  @roster:kents
  Scenario: A dom filter with a silo name lists that silo
    * > dude dom rec silo rec.kent
      | 🔴 | rec |
      |    | rec.kent |
      | (rec.benito) | |
      | (dude.kent) | |
