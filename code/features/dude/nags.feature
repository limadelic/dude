@roster:nagged
Feature: Dude nags

  Scenario: The nags list the waiting and blocked silos, not the idle one
    * > dude nags
      | bay.reed | permission |
      | moss.pike | needs login |
      | (bay.sand) | |
    * > dude nags
      | exit 0 |

  Scenario: Silos nags shows the nags under their doms
    * > dude silos nags
      | 🌊 | bay |
      |    | bay.reed |
      | 🌿 | moss |
      |    | moss.pike |
      | (bay.sand) | |
    * > dude silos nags
      | exit 0 |

  Scenario: A dom with nags keeps only that dom's nag
    * > dude dom bay nags
      | 🌊 | bay |
      |    | bay.reed |
      | (moss.pike) | |
      | (bay.sand) | |
    * > dude dom bay nags
      | exit 0 |
