@roster:nagged
Feature: Dude nags

  Scenario: The nags list the waiting and blocked silos, not the idle one
    * > dude nags
      | bay.reed | permission |
      | moss.pike | needs login |
      | (bay.sand) | |
    * > dude nags
      | exit 0 |

  Scenario: Silos nags shows the same numbered rows
    * > dude silos nags
      | 1 | bay.reed |
      | 2 | moss.pike |
      | (🌊) | |
      | (bay.sand) | |
    * > dude silos nags
      | exit 0 |

  Scenario: A dom with nags numbers only the nags of that dom
    * > dude dom bay nags
      | 1 | bay.reed |
      | (🌊) | |
      | (moss.pike) | |
      | (bay.sand) | |
    * > dude dom bay nags
      | exit 0 |

  Scenario: Words after nags go to the waiting and blocked silos, not the idle one
    * > dude nags hi there
      | nags: hi there |
      | sent to bay.reed |
      | sent to moss.pike |
      | exit 0 |
    * these silos got a message
      | bay.reed | hi there |
      | moss.pike | hi there |
