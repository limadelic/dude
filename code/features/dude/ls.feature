Feature: Ls lists the dudes, with their filters

  @roster:finches
  Scenario: A glob keeps the finch dudes under their doms
    * > dude ls *finch
      | 🎳 plum |
      | plum.finch |
      | 🔴 fig |
      | fig.finch |

  @roster:finches
  Scenario: A filter with no match says 0 dudes
    * > dude ls *gecko*
      | 0 dudes |

  @roster:finches
  Scenario: An unknown name fails as too wide
    * > dude ls gecko
      | failed: set too wide |

  @roster:finches
  Scenario: Rename of two dudes fails and counts dudes
    * > dude ls *finch mv gecko
      | failed: one name for 2 dudes |
