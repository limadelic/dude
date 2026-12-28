@roster:roosts
Feature: Local after a compaction

  @hook:compact
  Scenario: After a compaction
    * > dude local
      """
      Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.md. Tidy the whole local with dude edit KEY WORDS, dude edit KEY off cuts a line: one short line per key, cut what is done or old, move the details of a dude to its local, 40 lines and 6 KB at most. Never cut or reword the riley line.
      """

  @hook:recap
  Scenario: A recap after a compaction
    * > dude recap
      """
      Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.md. Tidy the whole local with dude edit KEY WORDS, dude edit KEY off cuts a line: one short line per key, cut what is done or old, move the details of a dude to its local, 40 lines and 6 KB at most. Never cut or reword the riley line.
      """

  @hook:precompact
  Scenario: Before a compaction
    * > dude local
      """
      The local at ~/dune/.claude/dudes/sage/CLAUDE.local.md holds all state. Keep only this path.
      """

  @hook:recap
  Scenario: Recap line prints where the local is
    * > dude recap line
      """
      Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.md. Tidy the whole local with dude edit KEY WORDS, dude edit KEY off cuts a line: one short line per key, cut what is done or old, move the details of a dude to its local, 40 lines and 6 KB at most. Never cut or reword the riley line.
      """

  @roster:roostfat @hook:recap
  Scenario: After a compaction it orders the merge and the tidy
    * > dude recap
      """
      Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.md. It is 42 lines and 1.1 KB. Merge its New section into Todo and Rules, remove the New section and its heading, then tidy the whole local with dude edit KEY WORDS, dude edit KEY off cuts a line: one short line per key, cut what is done or old, move the details of a dude to its local, 40 lines and 6 KB at most. Never cut or reword the riley line.
      """

  @roster:roostfat @hook:prompt
  Scenario: A prompt over the cap orders the tidy again
    * > dude recap
      """
      Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.md. It is 42 lines and 1.1 KB. Merge its New section into Todo and Rules, remove the New section and its heading, then tidy the whole local with dude edit KEY WORDS, dude edit KEY off cuts a line: one short line per key, cut what is done or old, move the details of a dude to its local, 40 lines and 6 KB at most. Never cut or reword the riley line.
      """

  @hook:prompt
  Scenario: A prompt under the cap says only where the local is
    * > dude recap
      """
      Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.md.
      """
    * > cat ~/dune/.claude/dudes/sage/CLAUDE.local.md
      """
      ## Rules
      - tone: plain words since Dec 2
      - scope: dune only
      # Locals
      - dune.sage ⑂ ember: CLAUDE.local.ember.md
      """

  @roster:roostwords @hook:precompactwords
  Scenario: Before a compaction the new words go in the local one time
    * > dude recap
      """
      The local at ~/dune/.claude/dudes/sage/CLAUDE.local.md holds all state. Keep only the riley below and this path.
      - riley: keep the   rug, "man"
      """
    * > dude recap
      """
      The local at ~/dune/.claude/dudes/sage/CLAUDE.local.md holds all state. Keep only the riley below and this path.
      - riley: keep the   rug, "man"
      """
    * > cat ~/dune/.claude/dudes/sage/CLAUDE.local.md
      """
      ## Riley
      - riley: keep the   rug, "man"

      ## New

      - ship it
      """

  @roster:roostjam @hook:precompactwords
  Scenario: Before a compaction the words are saved with no lock too
    * > dude recap
      """
      The local at ~/dune/.claude/dudes/sage/CLAUDE.local.md holds all state. Keep only this path.
      """
    * > cat ~/dune/.claude/dudes/sage/CLAUDE.local.md
      """
      ## Rules
      - tone: plain words

      ## New

      - ship it
      """

  @roster:roostpast @hook:precompactwords
  Scenario: Before a compaction only the words since the last one go in the local
    * > dude recap
      """
      The local at ~/dune/.claude/dudes/sage/CLAUDE.local.md holds all state. Keep only this path.
      """
    * > cat ~/dune/.claude/dudes/sage/CLAUDE.local.md
      """
      ## Rules
      - tone: plain words

      ## New

      - ship it
      """

  Scenario: Recap guard prints nothing
    * > dude recap guard

  Scenario Outline: A word after recap gives its usage, for <word>
    * > dude recap <word>
      """
      dude recap  # Before a compact, save what you typed in the local (dude hooks on runs it)
      """

    Examples:
      | word  |
      | donny |
      | nope  |
