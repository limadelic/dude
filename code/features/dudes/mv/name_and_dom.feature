@roster:renaming
Feature: Name and dom

  Rule: Mv gives a new name and a new dom in one go

    Scenario: The dude gets the new name and moves into the dom
      * > dude otter mv wren dom plum
        """
        otter is wren now
        otter ⑂ dew is wren ⑂ dew now
        moved wren: ~/dom/fig  🔴 → ~/dom/plum  🎳
        moved wren ⑂ dew: ~/dom/fig  🔴 → ~/dom/plum  🎳
        """
      * > dude dom plum
        """
        🎳 plum
          crow
          jay
          wren
          wren ⑂ dew
        """
      * > cat ~/plum/.claude/dudes/wren/CLAUDE.local.md
        """
        ## Locals

        - dew: ~/plum/.claude/dudes/wren/CLAUDE.local.dew.md

        # wren
        """
      * > cat ~/plum/.claude/dudes/wren/CLAUDE.md
        | You are wren, a solo of plum. |

    Scenario: A fork gets the new name and moves into the dom
      * > dude fork dew mv fog dom plum
        """
        otter ⑂ dew is fog now
        moved fog: ~/dom/fig  🔴 → ~/dom/plum  🎳
        """

    Scenario: A fork leaves its parent and moves into a dom, then turns off and on
      * > dude otter ⑂ dew mv crowd dom plum
        """
        otter ⑂ dew is crowd now
        moved crowd: ~/dom/fig  🔴 → ~/dom/plum  🎳
        """
      * > dude dom plum
        """
        🎳 plum
          crow
          crowd
          jay
        """
      * > dude crowd off
        | off: crowd |
      * > dude crowd on
        | on: crowd |

  Rule: The new name may be the name of the dom

    Scenario: The new name may be the name of the dom
      * > dude otter mv plum dom plum
        """
        otter is plum now
        otter ⑂ dew is plum ⑂ dew now
        moved plum: ~/dom/fig  🔴 → ~/dom/plum  🎳
        moved plum ⑂ dew: ~/dom/fig  🔴 → ~/dom/plum  🎳
        """
      * > dude dom plum
        """
        🎳 plum
          plum
          plum ⑂ dew
          crow
          jay
        """

  Rule: A fork that moves into a home that is there keeps its files

    @roster:crowded
    Scenario: A fork that moves into a home that is there keeps its files
      * > dude otter ⑂ dew mv crowd dom plum
        """
        otter ⑂ dew is crowd now
        moved crowd: ~/dom/fig  🔴 → ~/dom/plum  🎳
        """
      * > cat ~/plum/.claude/dudes/crowd/CLAUDE.local.md
        """
        dew keeps its rules
        """
      * > cat ~/plum/.claude/dudes/crowd/CLAUDE.local.md.bak
        """
        the local there
        """

  Rule: A dom that is not there, or a taken name, changes nothing

    Scenario: mv into a dom that does not exist changes nothing
      * > dude otter mv wren dom gecko
        | unknown dom: gecko |
      * > dude dom fig
        """
        🔴 fig
          fig.oak
          ~finch
          otter
          otter ⑂ dew
          reed
        """

    Scenario: A taken name with a good dom changes nothing
      * > dude otter mv crow dom plum
        | crow is there already |
      * > dude dom fig
        """
        🔴 fig
          fig.oak
          ~finch
          otter
          otter ⑂ dew
          reed
        """

  Rule: A dom with no label refuses the rename

    @roster:folders
    Scenario: A dom with no label refuses the rename and changes nothing
      * > cp ~/.claude/dude/roster.json ~/before
      * > dude bay.reed ⑂ tide mv tern dom reef
        | no label for reef |
      * > diff -s ~/before ~/.claude/dude/roster.json
        | are identical |

  Rule: An off dude or fork stops the move, nothing changes

    @roster:offfork
    Scenario: An off fork stops the new name and dom, nothing changes
      * > dude wren mv sage dom plum
        | wren ⑂ dew is off |
      * > dude dom fig
        """
        🔴 fig
          ~wren
        """
