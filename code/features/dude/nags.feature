@roster:nagged
Feature: Dude nags

  Scenario: The nags list the waiting and blocked dudes
    * > dude nags
      | bay.reed | permission |
      | moss.pike | needs login |

  Scenario: A dom lists its own nags
    * > dude dom bay nags
      | bay.reed | permission |

  Scenario: Words after nags go to the waiting and blocked dudes
    * > dude nags hi there
      """
      “hi there” → sent to bay.reed
      “hi there” → sent to moss.pike
      """
