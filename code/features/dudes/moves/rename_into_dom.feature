@roster:renaming
Feature: Mv renames a dude and moves it into a dom in one command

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

  Scenario: A fork gets the new name and moves into the dom
    * > dude fork dew mv fog dom plum
      """
      otter ⑂ dew is fog now
      moved fog: ~/dom/fig  🔴 → ~/dom/plum  🎳
      """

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

  @roster:folders
  Scenario: A dom with no label refuses the rename and changes nothing
    * > dude bay.reed ⑂ tide mv tern dom reef
      | no label for reef |
    * > dude dom bay
      """
      bay
        ~bay.reed
      """
    * > jq -r '.silos|keys[]' ~/.claude/dude/roster.json
      """
      bay.reed
      bay.reed ⑂ tide
      dune.sage
      elm.wren
      fir.lark
      lark
      moss.fern
      reef.sage
      zed
      zed ⑂ spark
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

  @roster:offfork
  Scenario: An off fork stops the mv before any rename or move
    * > dude wren mv sage dom plum
      | wren ⑂ dew is off |
    * > dude dom fig
      """
      🔴 fig
        ~wren
      """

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
