@roster:renaming
Feature: Mv into a dom changes the dom in the first line of the dude

  Scenario: The first line of CLAUDE.md names the new dom
    * > dude otter mv plum
      | moved otter: ~/dom/fig  🔴 → ~/dom/plum  🎳 |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.md
      """
      You are otter, a solo of plum.
      """

  Scenario: A refused move keeps the first line
    * > dude otter mv dom gecko
      | failed: unknown dom: gecko |
    * > cat ~/fig/.claude/silos/otter/CLAUDE.md
      """
      You are otter, a solo of fig.
      """

  Scenario: A new name and a new dom change the first line at the new home
    * > dude otter mv wren dom plum
      """
      otter is wren now
      otter ⑂ dew is wren ⑂ dew now
      moved wren: ~/dom/fig  🔴 → ~/dom/plum  🎳
      moved wren ⑂ dew: ~/dom/fig  🔴 → ~/dom/plum  🎳
      """
    * > cat ~/plum/.claude/dudes/wren/CLAUDE.md
      """
      You are wren, a solo of plum.
      """
