Feature: Ls rm N takes out the row of that number

  @roster:rmnumber
  Scenario: Ls rm 2 takes a plain session off the list and it stays off
    * > dude ls
      | 🎳 plum                   |
      | 1  plum                   |
      | 2  Maple attic disk full  |
      | 3  otter                  |
      | 4  otter ⑂ feat           |
    * > dude ls rm 2
      | off the list: Maple attic disk full |
    * > dude ls
      | 🎳 plum         |
      | 1  plum         |
      | 2  otter        |
      | 3  otter ⑂ feat |

  @roster:offonly
  Scenario: Ls rm 1 takes a plain session off the list with no roster
    * > dude ls
      | 1  Maple attic disk full |
      | 2  crow                  |
    * > dude ls rm 1
      | off the list: Maple attic disk full |
    * > dude ls
      | 1  crow |

  @roster:rmnumber
  Scenario: Ls rm 1 takes out the dude of that row like dude NAME rm
    * > dude ls rm 1
      | removed: plum |
    * > dude ls
      | 🎳 plum                   |
      | 1  Maple attic disk full  |
      | 2  otter                  |
      | 3  otter ⑂ feat           |

  @roster:rmnumber
  Scenario: Ls rm 1 takes out plum and no other dude, whole output
    * > dude ls rm 1
      """
      removed: plum
      """
    * > dude ls
      """
      🎳 plum
        1  Maple attic disk full
        2  otter
        3  otter ⑂ feat
      """

  @roster:rmnumber
  Scenario: Ls rm 2 2 takes one row out, the same number counts one time
    * > dude ls rm 2 2
      | off the list: Maple attic disk full |
    * > dude ls
      | 🎳 plum         |
      | 1  plum         |
      | 2  otter        |
      | 3  otter ⑂ feat |

  @roster:rmnumber
  Scenario: Ls rm 2 9 takes nothing out when one number is not a row
    * > dude ls rm 2 9
      | no dude 9 |
    * > dude ls
      | 🎳 plum                   |
      | 1  plum                   |
      | 2  Maple attic disk full  |
      | 3  otter                  |
      | 4  otter ⑂ feat           |

  @roster:rmnumber
  Scenario: Ls rm 9 names no row and takes nothing out
    * > dude ls rm 9
      | no dude 9 |
    * > dude ls otter
      | 🎳 plum |
      | otter   |

  @roster:rmnumber
  Scenario: Ls rm 4 takes out a fork of the list, whole output
    * > dude ls rm 4
      """
      removed: otter ⑂ feat
      """
    * > dude ls
      """
      🎳 plum
        1  plum
        2  Maple attic disk full
        3  otter
      """

  @roster:rmnumber
  Scenario: Ls rm 1 3 with Maple left between, whole output
    * > dude ls rm 1 3
      """
      removed: plum
      removed: otter
      """
    * > dude ls
      """
      🎳 plum
        1  Maple attic disk full
        2  otter ⑂ feat
      """

  @roster:rmtwin
  Scenario: Ls rm 1 2 takes out both open sessions with one title
    * > dude ls
      | 1  crow |
      | 2  crow |
    * > dude ls rm 1 2
      | off the list: crow |
      | off the list: crow |
    * > dude ls
      | no dudes yet, start with: dude yolo |

  @roster:removedlive
  Scenario: Ls rm 1 takes the only dude off the list and no dude is left
    * > dude ls
      """
        1  dude
      """
    * > dude ls rm 1
      """
      off the list: dude
      """
    * > dude ls
      | no dudes yet, start with: dude yolo |

  @roster:removedlive
  Scenario: Ls rm 2 on a missing row says no dude 2 and the dude stays
    * > dude ls rm 2
      """
      no dude 2
      """
    * > dude ls
      """
        1  dude
      """

  @roster:rmnumber
  Scenario: Ls rm 2 takes a session with a space off the list, whole output
    * > dude ls rm 2
      """
      off the list: Maple attic disk full
      """
    * > dude ls
      """
      🎳 plum
        1  plum
        2  otter
        3  otter ⑂ feat
      """

  @roster:removedfree @claude:trusts_fig
  Scenario: Rm dude keeps the rules of its fork in forks, and new prints only made
    * > dude rm dude
      | removed: dude |
    * > cat ~/.claude/dude/forks/7f1a2b62-3000-4000-8000-000000003002/CLAUDE.md
      """
      You are dude.
      """
    * > dude new
      """
      made: dude
      """

  @hook:removed @roster:removedfree @claude:trusts_fig
  Scenario: The fork of a removed dude prints the old rules, with no label
    * > dude rm dude
      | removed: dude |
    * > dude new
      """
      made: dude
      """
    * > dude home_file ~/fig/.claude/dudes/dude/CLAUDE.md
      """
      You are dude.
      """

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
