@roster:kents
Feature: Dude doms

  Scenario: Each dom shows its emoji, its name and its count
    * > dude doms
      | 🎳 dude | 3 |
      | 🔴 rec | 3 |

  Scenario: Doms exits 0
    * > dude doms
      | exit 0 |

  Scenario: The count matches the rows of dude dom
    * > dude dom dude
      | dude |
      | dude.kent |
      | gito |
    * > dude doms
      | 🎳 dude | 3 |

  Scenario: No path is shown
    * > dude doms
      | (~/) |
