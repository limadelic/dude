Feature: Dude minus filters

  @roster:types
  Scenario: A minus filter takes its matches out
    * > dude idols -forks
      | cedar           |
      | (cedar ⑂ birch) |
      | (cedar ⑂ fir)   |
      | exit 0          |

  @roster:mixed
  Scenario: A minus type takes that type out of a dom
    * > dude dom elm -idols
      | elm.wren   |
      | elm.moth   |
      | (elm.fern) |
      | exit 0     |

  @roster:finches
  Scenario: A minus glob takes out the names that match
    * > dude silos -*finch*
      | otter        |
      | fig.heron    |
      | (plum.finch) |
      | (fig.finch)  |
      | exit 0       |

  @roster:roles
  Scenario: Two minus filters take out both
    * > dude silos -forks -*finch*
      | fig.dash            |
      | fig.sage            |
      | (oak.finch)         |
      | (fig.finch)         |
      | (fig.finch ⑂ sprig) |
      | (dev.finch ⑂ mint)  |
      | (fig.dash ⑂ spark)  |
      | exit 0              |

  @roster:roles
  Scenario: A minus filter works before another filter
    * > dude dom fig -forks idols
      | fig.finch           |
      | fig.dash            |
      | fig.sage            |
      | (fig.finch ⑂ sprig) |
      | (fig.dash ⑂ spark)  |
      | exit 0              |

  @roster:types
  Scenario: A minus word that is no filter shows the usage
    * > dude idols -gecko
      | Usage: |
      | exit 1 |

  @roster:types
  Scenario: A minus filter alone takes its matches out of all silos
    * > dude -forks
      | cedar           |
      | (cedar ⑂ birch) |
      | (cedar ⑂ fir)   |
      | exit 0          |

  @roster:figforks
  Scenario: A bare minus fork takes the forks out of the silos
    * > dude silos -fork
      | otter |
      | (reed ⑂ feat) |
      | exit 0 |
