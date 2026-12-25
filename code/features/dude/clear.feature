@roster:pending
Feature: Off and rm clear the nags and the loops of a set

  Scenario: Off clears only the nags of the set
    * > dude dom bay nags off
      | exit 0 |
    * > dude nags
      | ash.wren |
      | (bay.reed) |

  Scenario: Nags off stops no dude
    * > dude dom bay nags off
      | exit 0 |
    * no claude call was made

  Scenario: Rm takes the number that the list of the set shows
    * > dude dom bay nags
      | 1 | bay.reed |
    * > dude dom bay nags rm 1
      | exit 0 |
    * > dude nags
      | ash.wren |
      | (bay.reed) |

  Scenario: With nags and loops, off clears the last one and the other narrows
    * > dude nags loops off
      | exit 0 |
    * > dude loops
      | bay.sand |
      | (bay.reed) |
    * > dude nags
      | ash.wren |
      | bay.reed |

  Scenario: With loops and nags, off clears the last one and the other narrows
    * > dude loops nags off
      | exit 0 |
    * > dude nags
      | ash.wren |
      | (bay.reed) |
    * > dude loops
      | bay.sand |
      | bay.reed |

  Scenario: -nags takes out the dudes that nag and lists the others
    * > dude dom bay -nags
      | 🌊 bay |
      | bay.sand |
      | (bay.reed) |
      | exit 0 |
