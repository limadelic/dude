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
