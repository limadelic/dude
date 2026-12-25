Feature: Ls lists the dudes, with their filters

  @roster:finches
  Scenario: A glob keeps the finch dudes under their doms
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
  Scenario: The help of ls has no word silo
    * > dude help ls
      | dude ls [FILTERS] |
      | List the dudes under their doms |
      | exit 0 |
    * the output has no word "silo"

  @roster:finches
  Scenario: A filter with no match says 0 dudes and no word silo
    * > dude ls *gecko*
      | 0 dudes |
      | exit 0 |
    * the output has no word "silo"

  @roster:finches
  Scenario: An unknown name fails as too wide
    * > dude ls gecko
      | failed: set too wide |
      | exit 1 |

  @roster:finches
  Scenario: Rename of two dudes fails and counts dudes
    * > dude ls *finch mv gecko
      | failed: one name for 2 dudes |
      | exit 1 |
