@roster:ownhome
Feature: Rm of a dude with a live fork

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