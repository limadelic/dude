@roster:renaming
Feature: Mv renames a dude and moves it into a dom in one command

  Scenario: The dude gets the new name and moves into the dom
    * > dude otter mv wren dom plum
      """
      otter is wren now
      moved wren: ~/dom/fig  🔴 → ~/dom/plum  🎳
      """
    * > dude dom plum
      """
      🎳 plum
        crow
        jay
        wren
      """
    * > cat ~/plum/.claude/dudes/wren/CLAUDE.local.md
      """
      ## Locals

      - dew: ~/plum/.claude/dudes/wren/CLAUDE.local.dew.md

      # otter
      """

  Scenario: The dude comes back from its new home
    * > dude otter mv wren dom plum
      """
      otter is wren now
      moved wren: ~/dom/fig  🔴 → ~/dom/plum  🎳
      """
    * > dude wren off
    * > dude wren on

  Scenario: The new name may be the name of the dom
    * > dude otter mv plum dom plum
      """
      otter is plum now
      moved plum: ~/dom/fig  🔴 → ~/dom/plum  🎳
      """
    * > dude dom plum
      """
      🎳 plum
        plum
        crow
        jay
      """

  Scenario: A fork gets the new name and moves into the dom
    * > dude fork dew mv fog dom plum
      """
      otter ⑂ dew is fog now
      moved fog: ~/dom/fig  🔴 → ~/dom/plum  🎳
      """

  Scenario: A dom that does not exist changes nothing
    * > dude otter mv wren dom gecko
      | unknown dom: gecko |
    * > dude dom fig
      """
      🔴 fig
        fig.oak
        ~finch
        ~heron
        otter
        otter ⑂ dew
        reed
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
