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

  @roster:claimed
  Scenario: A dom with no roster don takes the don its CLAUDE.md names
    * > dude dons
      | 🐜 | ada |
      | 🐝 | bee |
