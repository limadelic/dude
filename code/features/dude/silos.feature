Feature: Silos

  @roster:kents
  Scenario: A glob keeps the kent silos under their doms
    * > dude silos *kent
      | 🎳 | dude       |
      |    | dude.kent  |
      | 🔴 | rec        |
      |    | rec.kent   |
      | (rec.benito) | |
      | (gito)       | |
