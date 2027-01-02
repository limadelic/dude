Feature: Rm

  Rule: Rm strikes the fork through

    @roster:painted
    Scenario: Fork rm strikes the fork through
      * > dude fork tern rm
        | removed: plum.finch ⑂ tern |

  Rule: A live fork stays, with its local, when its dude goes

    @roster:ownhome
    Scenario: A live fork keeps its local when its dude goes
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > dude "otter ⑂ kit" set task write the sheet
      * > dude otter rm
        | removed: otter |
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.local.kit.md
        | task: write the sheet |
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
        | No such file or directory |

    @roster:retired
    Scenario: The dude is struck and its live fork stays live
      * > dude heron rm
        | removed: heron |
      * > dude dom plum
        | heron ⑂ dew |
        | heron ⑂ mist |

  Rule: The removed dude comes back with its own name and files

    @roster:ownhome
    Scenario: The removed dude comes back with its own name
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > dude "otter ⑂ kit" set task write the sheet
      * > dude otter rm
        | removed: otter |
      * > dude otter on
        """
        back: otter
        """
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.local.kit.md
        | task: write the sheet |
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
        | otter notes |

  Rule: A dude and its fork go and come back in one command

    @roster:ownhome
    Scenario: A dude and its fork go and come back in one command
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > dude "otter ⑂ kit" set task write the sheet
      * > dude ls
        | 1  otter       |
        | 2  otter ⑂ kit |
      * > dude ls rm 1 2
        """
        removed: otter
        removed: otter ⑂ kit
        """
      * > dude -rm otter
        """
        back: otter
        """
      * > dude -rm "otter ⑂ kit"
        """
        back: otter ⑂ kit
        """
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.local.kit.md
        | task: write the sheet |

  Rule: The removed fork comes back with its local

    @roster:ownhome
    Scenario: The removed fork comes back with its local
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > dude "otter ⑂ kit" set task write the sheet
      * > dude "otter ⑂ kit" rm
        | removed: otter ⑂ kit |
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > dude -rm "otter ⑂ kit"
        """
        back: otter ⑂ kit1
        """
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.local.kit1.md
        | task: write the sheet |

  Rule: A new dude can take the name of the removed one

    @roster:ownhome
    Scenario: A new dude can take the name of the removed one
      * > cd ~/fig
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > dude otter rm
        | removed: otter |
      * > dude new otter
        """
        made: otter
        """

  Rule: A new fork does not read the local of the removed one

    @roster:ownhome
    Scenario: A new fork does not read the local of the removed one
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > dude "otter ⑂ kit" set task write the sheet
      * > dude "otter ⑂ kit" rm
        | removed: otter ⑂ kit |
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.local.kit.md
        """
        # otter ⑂ kit
        """

  Rule: A fork leaves the name of its removed parent free

    @roster:ownhome
    Scenario: A fork that comes back first leaves the name of its parent free
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > dude "otter ⑂ kit" set task write the sheet
      * > dude "otter ⑂ kit" rm
        | removed: otter ⑂ kit |
      * > dude otter rm
        | removed: otter |
      * > dude "otter ⑂ kit" on
        """
        back: otter ⑂ kit
        """
      * > dude otter on
        """
        back: otter
        """
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.local.kit.md
        | task: write the sheet |

    @roster:ownhome
    Scenario: A live fork that goes off and on leaves the name of its parent free
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > dude otter rm
        | removed: otter |
      * > dude "otter ⑂ kit" off
        | off: otter ⑂ kit |
      * > dude "otter ⑂ kit" on
        """
        on: otter ⑂ kit
        """
      * > dude otter on
        """
        back: otter
        """

  Rule: A removed fork follows the new name of its parent

    @roster:ownhome
    Scenario: A removed fork follows the new name of its parent
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > dude "otter ⑂ kit" set task write the sheet
      * > dude "otter ⑂ kit" rm
        | removed: otter ⑂ kit |
      * > dude otter mv otterx
        | otter is otterx now |
      * > dude "otterx ⑂ kit" on
        """
        back: otterx ⑂ kit
        """
      * > cat ~/fig/.claude/dudes/otterx/CLAUDE.local.kit.md
        | # otterx ⑂ kit        |
        | task: write the sheet |

  Rule: Rm of an off fork takes it off the list

    @roster:faded
    Scenario: A dude that is off leaves the list
      * > dude plum.finch ⑂ tern rm
        """
        removed: plum.finch ⑂ tern
        """
      * > dude ls
        """
        ash
          1  ash.heron
        plum
          2  plum.finch
          3  plum.wren
        fig
          4  fig.finch
          5  fig.finch ⑂ egret
          6  fig.lark
        """

  Rule: -rm of a live dude or fork says it is on already

    @roster:retired
    Scenario: Rm of a live fork by its short name says it is on already
      * > dude dew -rm
        | heron ⑂ dew is on already |

    @roster:alone
    Scenario: -rm of a live dude says it is on already
      * > dude -rm
        | dude is on already |

    @roster:alone
    Scenario: -rm of a live dude by name says it is on already
      * > dude dude -rm
        | dude is on already |

  Rule: A short name that two forks have asks for the full one

    @roster:removedfork
    Scenario: -rm by a short name that two forks have asks for the full one
      * > dude dew -rm
        | more than one dude named dew: heron ⑂ dew, plum ⑂ dew |
      * > dude "plum ⑂ dew" -rm
        | back: plum ⑂ dew |
