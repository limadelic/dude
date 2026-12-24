Feature: Ls lists the dudes, with their filters

  @roster:finches
  Scenario: A glob keeps the finch silos under their doms
    * > dude ls *finch
      | 🎳          | plum       |
      |             | plum.finch |
      | 🔴          | fig        |
      |             | fig.finch  |
      | (fig.heron) |            |
      | (otter)     |            |

  @roster:finches
  Scenario: Silos is no command now and gives the usage
    * > dude silos
      | Usage: |
      | exit 1 |
    * > dude silos dom rec
      | Usage: |
      | exit 1 |

  @roster:finches
  Scenario: Ls prints no word silo
    * > dude ls
      | exit 0 |
    * the output has no word "silo"

  @roster:finches
  Scenario: A filter with no match says 0 dudes and no word silo
    * > dude ls *gecko*
      | 0 dudes |
      | exit 0 |
    * the output has no word "silo"

  @roster:finches
  Scenario: An unknown silo name fails as no dude
    * > dude ls silo gecko
      | no dude named gecko |
      | exit 1 |

  @roster:finches
  Scenario: Rename of two dudes fails and counts dudes
    * > dude ls *finch mv gecko
      | failed: one name for 2 dudes |
      | exit 1 |
