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

  @roster:summary @jobs:summary
  Scenario: A compact summary is no nag
    * > dude nags
      | 1  fig.ash |
      | Is the Summary: line right? |

  Scenario: Words after nags go to the waiting and blocked dudes
    * > dude nags hi there
      """
      bay.reed waits on a prompt, attach to answer
      “hi there” → sent to moss.pike
      """
