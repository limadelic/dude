@roster:nagged
Feature: Dude nags

  Scenario: The nags list the waiting and blocked dudes
    * > dude nags
      | 1  bay.reed |
      | permission prompt: |
      | 2  moss.pike |
      | needs login |

  Scenario: A dom lists its own nags
    * > dude dom bay nags
      | 1  bay.reed |
      | permission prompt: |

  Scenario: Words after nags go to the waiting and blocked dudes
    * > dude nags hi there
      """
      bay.reed waits on a prompt, attach to answer
      “hi there” → sent to moss.pike
      """
