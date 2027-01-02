Feature: Nags

  Rule: Nags list the waiting and blocked dudes

    @roster:nagged
    Scenario: The nags list the waiting and blocked dudes
      * > dude nags
        | 1  bay.reed |
        | permission prompt: |
        | 2  moss.pike |
        | needs login |

    @roster:nagged
    Scenario: A dom lists its own nags
      * > dude dom bay nags
        | 1  bay.reed |
        | permission prompt: |

  Rule: A compact summary is no nag

    @roster:nagged @roster:summary @jobs:summary
    Scenario: A compact summary is no nag
      * > dude nags
        | 1  fig.ash |
        | Is the Summary: line right? |

  Rule: Words after nags go to the dudes that nag

    @roster:nagged
    Scenario: Words after nags go to the waiting and blocked dudes
      * > dude nags hi there
        """
        bay.reed waits on a prompt, attach to answer
        “hi there” → sent to moss.pike
        """

  Rule: Nags rm cuts the nag with that number

    @roster:nagged
    Scenario: A cut prints the row of the nag it took
      * > dude nags rm 2
        | 2  moss.pike |
        | needs login |

    @roster:nagged
    Scenario: Nags rm cuts the blocked nag with that number
      * > dude nags rm 2
        | 2  moss.pike |
      * > dude nags
        | 1  bay.reed |
        | permission prompt: |
      * > dude moss.pike nags

    @roster:pending
    Scenario: Rm takes the number that the list of the set shows
      * > dude dom bay nags
        | 1  bay.reed |
      * > dude dom bay nags rm 1
        | 1  bay.reed |
        | needs login |
      * > dude nags
        | ash.wren |

  Rule: Off clears the blocked nags of the set

    @roster:nagged
    Scenario: Nags off clears the blocked nags and names the one that waits on a prompt
      * > dude nags off
        | nags: 1 waits on a prompt, attach to answer |
        | 2  moss.pike |
        | needs login |
      * > dude nags
        | 1  bay.reed |
        | permission prompt: |
      * > dude moss.pike nags

    @roster:pending
    Scenario Outline: <command> clears the nags of the set
      * > dude dom bay nags <command>
        | 1  bay.reed |
        | needs login |
      * > dude nags
        | ash.wren |

      Examples:
        | command |
        | off     |
        | rm      |

  Rule: With nags and loops, off clears the last, the first narrows

    @roster:pending
    Scenario: With nags and loops, off clears the last one and the other narrows
      * > dude nags loops off
        | “remove Every 5 minutes check the tide” → sent to bay.reed |
      * > dude loops
        | bay.sand |
      * > dude nags
        | ash.wren |
        | bay.reed |

    @roster:pending
    Scenario: With loops and nags, off clears the last one and the other narrows
      * > dude loops nags off
        | 1  bay.reed |
        | needs login |
      * > dude nags
        | ash.wren |
      * > dude loops
        | bay.sand |
        | bay.reed |

  Rule: -nags takes out the dudes that nag

    @roster:pending
    Scenario: -nags takes out the dudes that nag and lists the others
      * > dude dom bay -nags
        | 🌊 bay |
        | bay.sand |

  Rule: A dude cuts its own nag, by number or by off

    @roster:pending @dude:bay.reed
    Scenario: A dude cuts its own nag with the number it saw
      * > dude nags
        | 1  ash.wren |
        | 2  bay.reed |
      * > dude nags rm 2
        | 2  bay.reed |
      * > dude nags
        | ash.wren |

    @roster:pending @dude:bay.reed
    Scenario: Nags off typed by a dude cuts only its own
      * > dude nags
        | 1  ash.wren |
        | 2  bay.reed |
      * > dude nags off
        | 2  bay.reed |
      * > dude nags
        | ash.wren |

  Rule: A dude with no nag of its own cuts nothing

    @roster:pending @dude:bay.sand
    Scenario: Nags off with no nag of its own cuts nothing
      * > dude nags
        | 1  ash.wren |
        | 2  bay.reed |
      * > dude nags off
      * > dude nags
        | 1  ash.wren |
        | 2  bay.reed |

  Rule: A dude can not cut the nag of another dude

    @roster:pending @dude:bay.reed
    Scenario: A dude can not cut the nag of another dude
      * > dude nags
        | 1  ash.wren |
        | 2  bay.reed |
      * > dude nags rm 1
        """
        nag 1 belongs to ash.wren, cut your own with: dude nags off
        """
      * > dude nags
        | 1  ash.wren |
        | 2  bay.reed |
