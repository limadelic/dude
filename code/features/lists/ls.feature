Feature: Ls lists the dudes, with their filters

  @roster:finches
  Scenario: A glob keeps the finch dudes under their doms
    * > dude ls *finch
      | 🎳 plum     |
      | plum.finch |
      | 🔴 fig      |
      | fig.finch  |

  @roster:keyed
  Scenario: A roster with the dudes key lists its finch dudes
    * > dude ls *finch
      | 🎳 plum     |
      | plum.finch |
      | 🔴 fig      |
      | fig.finch  |

  @roster:finches
  Scenario: A filter with no match says 0 dudes
    * > dude ls *gecko*
      | 0 dudes |

  @roster:finches
  Scenario: Silos is no command now and gives the usage
    * > dude silos
      | Usage: dude FILTERS [COMMAND] |

  @roster:finches
  Scenario: A name that is no dude is refused
    * > dude ls gecko
      | no dude named gecko |

  @roster:finches
  Scenario: Rename of two dudes fails and counts dudes
    * > dude ls *finch mv gecko
      | one name for 2 dudes |
