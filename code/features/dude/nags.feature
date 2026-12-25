@roster:nagged
Feature: Dude nags

  Scenario: The nags list the waiting and blocked dudes, not the idle one
    * > dude nags
      | bay.reed | permission |
      | moss.pike | needs login |
      | (bay.sand) | |

  Scenario: Ls nags shows the same numbered rows
    * > dude ls nags
      | 1 | bay.reed |
      | 2 | moss.pike |
      | (🌊) | |
      | (bay.sand) | |

  Scenario: A dom with nags numbers only the nags of that dom
    * > dude dom bay nags
      | 1 | bay.reed |
      | (🌊) | |
      | (moss.pike) | |
      | (bay.sand) | |

  Scenario: Words after nags go to the waiting and blocked dudes, not the idle one
    * > dude nags hi there
      | “hi there” → sent to bay.reed |
      | “hi there” → sent to moss.pike |
    * these dudes got a message
      | bay.reed | hi there |
      | moss.pike | hi there |
