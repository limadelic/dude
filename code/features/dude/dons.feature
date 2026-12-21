Feature: Dude dons

  @roster:finches
  Scenario: Each dom shows its emoji and its don on one line, with no header
    * > dude dons
      | 🎳 | plum |
      | 🔴 | fig  |
    * > dude dons
      | (don)        |
      | (Dom)        |
      | (otter)      |
      | (plum.finch) |
      | (fig.finch)  |
      | (fig.heron)  |
      | exit 0       |

  @roster:donned
  Scenario: A roster don from silos.json wins over the dom name
    * > dude dons
      | 🔴 | fig.finch  |
      | 🎳 | plum.finch |

  @roster:donned
  Scenario: A dom shows its don in the dons row format
    * > dude don fig
      | 🔴 fig.finch |
      | (fig.heron)  |
      | (plum.finch) |
      | exit 0       |

  @roster:finches
  Scenario: A dom with no roster don shows its own name
    * > dude don plum
      | 🎳 plum      |
      | (plum.finch) |
      | exit 0       |

  @roster:finches
  Scenario: An unknown dom is an error
    * > dude don nobody
      | unknown dom: nobody |
      | exit 1              |

  @roster:finches
  Scenario: A bare don prints usage
    * > dude don
      | Usage: dude don DOM |
      | exit 1              |

  @roster:claimed
  Scenario: A dom with no roster don takes the don its CLAUDE.md names
    * > dude dons
      | 🐜 | ada |
      | 🐝 | bee |

  @roster:claimed
  Scenario: A dom with a CLAUDE.md don shows it in the dons row format
    * > dude don ant
      | 🐜 | ada |

  @roster:claimed
  Scenario: A dom with no CLAUDE.md don shows its own name
    * > dude don bee
      | 🐝 | bee |

  @roster:figforks
  Scenario: Dons with -fork lists the dons with no fork rows
    * > dude dons -fork
      | 🔴 otter |
      | 🎳 crow |
      | (reed ⑂ feat) |
      | exit 0 |

  @roster:figforks
  Scenario: Dons without an opt word keep the fork rows
    * > dude dons
      | reed ⑂ feat |
      | exit 0 |

  @roster:figforks
  Scenario: Dons with an unknown opt word prints dude's usage
    * > dude dons -bogus
      | Usage: dude FILTERS [COMMAND] |
      | (ERROR:) |
      | exit 1 |
