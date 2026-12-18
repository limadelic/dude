@roster:kents
Feature: Dude doms

  Scenario: Each dom shows its emoji and its count, with no don or path
    * > dude doms
      | 🎳 dude | 3 |
      | 🔴 rec | 3 |
    * > dude doms
      | (dude.kent) |
      | (~/) |
      | (bowl) |
      | exit 0 |

  Scenario: Each count is the rows of dude dom
    * > dude dom dude
      | dude |
      | dude.kent |
      | gito |
    * > dude dom rec
      | rec |
      | rec.kent |
      | rec.benito |
    * > dude doms
      | 🎳 dude | 3 |
      | 🔴 rec | 3 |
