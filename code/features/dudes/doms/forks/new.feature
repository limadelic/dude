Feature: New

  Rule: A new fork sits beside its parent

    @roster:otterfig @jobs:otterblue
    Scenario: A new fork of a blue parent is listed with it and is blue
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > dude ls
        """
        fig
          ~1  otter
          2  otter ⑂ kit
        """
      * > grep -c blue ~/.claude/jobs/1a2b3c4d/state.json
        """
        1
        """

    @roster:figforks
    Scenario: A plain name takes a new fork
      * > dude otter new fork kit
        | made: otter ⑂ kit |

    @roster:figforks
    Scenario: A new fork takes another dude's name
      * > dude otter new fork reed
        | made: otter ⑂ reed |

  Rule: New fork in a session makes a fork of that dude

    @roster:otterfig @jobs:otterblue @dude:otter
    Scenario: New fork in the session of a dude makes its fork
      * > dude new fork zorro
        | made: otter ⑂ zorro |
      * > dude ls
        """
        fig
          ~1  otter
          2  otter ⑂ zorro
        """

  Rule: A fork that did not start leaves nothing

    @roster:locals @claude:broken_then_good
    Scenario: A failed fork is undone and can be tried again
      * > dude otter new fork kit
        """
        🔴 fig
          ~otter
        otter ⑂ kit: the job did not start
        """
      * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
        """
        # otter

        ## Locals

        - dew: ~/fig/.claude/silos/otter/CLAUDE.local.dew.md
        - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
        """
      * > cat ~/fig/.claude/silos/otter/CLAUDE.local.kit.md
        """
        cat: ~/fig/.claude/silos/otter/CLAUDE.local.kit.md: No such file or directory
        """
      * > dude otter new fork kit
        | made: otter ⑂ kit |
