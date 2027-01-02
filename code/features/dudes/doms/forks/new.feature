Feature: Forks new
  A fork is a copy of a dude for one feature.
  New fork makes a fork beside its parent.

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
      * > jq . ~/.claude/jobs/1a2b3c4d/state.json
        | "name": "otter ⑂ kit" |
        | "color": "blue" |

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

  Rule: A fork that did not start leaves no files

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

  Rule: A new fork beside a removed fork is made

    @roster:locals
    Scenario: A new fork of a dom with a removed fork is made
      * > dude otter ⑂ dew rm
        | removed: otter ⑂ dew |
      * > dude dom fig new fork kit
        """
        🔴 fig
          ~lark
          ~otter
        made: lark ⑂ kit
        made: otter ⑂ kit
        """

  Rule: A fork that can not be made is refused

    @roster:locals
    Scenario: A set with a live fork in it gets no new fork
      * > dude otter ⑂ dew rm
        | removed: otter ⑂ dew |
      * > dude forks new fork kit
        """
        🔴 fig
          ~lark ⑂ dew
          ~otter ⑂ fog
        lark ⑂ dew is a fork
        otter ⑂ fog is a fork
        """
      * > dude ls
        """
        🔴 fig
          ~1  lark
          ~2  otter
        """

    @roster:locals
    Scenario: A new fork of a dude and a fork makes nothing
      * > dude ls lark lark ⑂ dew new fork kit
        """
        lark ⑂ dew is a fork
        """
      * > cat ~/fig/.claude/silos/lark/CLAUDE.local.md
        """
        # lark

        ## Locals

        - dew: ~/fig/.claude/silos/lark/CLAUDE.local.dew.md
        """

    @roster:noid
    Scenario: A dude with no session gets no fork and stays in solos
      * > dude otter new fork kit
        | otter has no session |
      * > dude solos
        | otter |
      * > jq .silos ~/.claude/dude/roster.json
        """
        {
          "otter": {
            "dom": "fig",
            "type": "solo"
          }
        }
        """
      * > jq -r .doms.fig.label ~/.claude/dude/roster.json
        | fig |
      * > jq -r .doms.fig.path ~/.claude/dude/roster.json
        | ~/fig |

    @roster:figforks
    Scenario: A new fork with a taken name fails
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > dude otter new fork kit
        | otter ⑂ kit is there already |
