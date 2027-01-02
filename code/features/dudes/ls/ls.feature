Feature: Ls lists the dudes, with their filters

  @roster:finches
  Scenario: Rename of two dudes fails and counts dudes
    * > dude ls *finch mv gecko
      | one name for 2 dudes |
