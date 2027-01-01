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

  Scenario: Words after nags go to the waiting and blocked dudes
    * > dude nags hi there
      """
      bay.reed waits on a prompt, attach to answer
      “hi there” → sent to moss.pike
      """

  Scenario: Nags rm cuts the blocked nag with that number
    * > dude nags
      | 1  bay.reed |
      | permission prompt: |
      | 2  moss.pike |
      | needs login |
    * > dude nags rm 2
    * > dude nags
      | 1  bay.reed |
      | permission prompt: |
    * > dude moss.pike nags

  Scenario: Nags off clears the blocked nags and names the one that waits on a prompt
    * > dude nags
      | 1  bay.reed |
      | 2  moss.pike |
    * > dude nags off
      """
      nags: 1 waits on a prompt, attach to answer
      """
    * > dude nags
      | 1  bay.reed |
      | permission prompt: |
    * > dude moss.pike nags
