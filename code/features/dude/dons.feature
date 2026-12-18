@roster:kents
Feature: Dude dons

  Scenario: Each dom shows its emoji and its don on one line, with no header
    * > dude dons
      | 🎳 | dude |
      | 🔴 | rec  |
    * > dude dons
      | (don)        |
      | (Dom)        |
      | (gito)       |
      | (rec.kent)   |
      | (rec.benito) |
      | exit 0       |
