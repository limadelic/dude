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

  Scenario: A cut prints the row of the nag it took
    * > dude nags rm 2
      | 2  moss.pike |
      | needs login |

  Scenario: A repeat of a cut prints its row one time
    * > dude nags rm 2 2
      """
      2  moss.pike  31d  needs login
      """

  Scenario: Words after nags go to the waiting and blocked dudes
    * > dude nags hi there
      """
      bay.reed waits on a prompt, attach to answer
      “hi there” → sent to moss.pike
      """
