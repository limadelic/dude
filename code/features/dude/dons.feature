Feature: Dude dons

  @roster:kents
  Scenario: Each dom shows its emoji and its don on one line, with no header
    * > dude dons
      | 🎳 | dude |
      | 🔴 | rec  |
    * > dude dons
      | (don)        |
      | (Dom)        |
      | (gito)       |
      | (dude.kent)  |
      | (rec.kent)   |
      | (rec.benito) |
      | exit 0       |

  @roster:donned
  Scenario: A roster don from silos.json wins over the dom name
    * > dude dons
      | 🔴 | rec.kent |
      | 🎳 | dude     |

  @roster:donned
  Scenario: A dom shows its don in the dons row format
    * > dude don rec
      | 🔴 rec.kent |
      | (rec.benito) |
      | (dude.kent) |
      | exit 0 |

  @roster:kents
  Scenario: A dom with no roster don shows its own name
    * > dude don dude
      | 🎳 dude |
      | (dude.kent) |
      | exit 0 |

  @roster:kents
  Scenario: An unknown dom is an error
    * > dude don nobody
      | unknown dom: nobody |
      | exit 1 |

  @roster:kents
  Scenario: A bare don prints usage
    * > dude don
      | Usage: dude don DOM |
      | exit 1 |
