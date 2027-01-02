@roster:roosts
Feature: Before compact

  Rule: A compaction keeps only the path of the local

    Scenario: Before a compaction
      * > dude local < ~/precompact.json
        """
        The local at ~/dune/.claude/dudes/sage/CLAUDE.local.md holds all state. Keep only this path.
        """

  Rule: Before a compaction the words of the human go in the local

    @roster:roostwords
    Scenario: Before a compaction the words the human typed, "ship it", go in the local one time
      * > dude recap < ~/precompactwords.json
        | The local at ~/dune/.claude/dudes/sage/CLAUDE.local.md holds all state. |
        | Keep only the riley below and this path. |
        | riley: keep the   rug, "man" |
      * > dude recap < ~/precompactwords.json
        | The local at ~/dune/.claude/dudes/sage/CLAUDE.local.md holds all state. |
        | Keep only the riley below and this path. |
        | riley: keep the   rug, "man" |
      * > cat ~/dune/.claude/dudes/sage/CLAUDE.local.md
        """
        ## Riley
        - riley: keep the   rug, "man"

        ## New

        - ship it
        """

  Rule: Only the words typed since the last compaction are saved

    @roster:roostpast
    Scenario: dude recap saves "rake the sand", typed after the last compaction, and leaves out "paint the boat"
      * > dude recap < ~/precompactwords.json
        """
        The local at ~/dune/.claude/dudes/sage/CLAUDE.local.md holds all state. Keep only this path.
        """
      * > cat ~/dune/.claude/dudes/sage/CLAUDE.local.md
        """
        ## Rules
        - tone: plain words

        ## New

        - rake the sand
        """

  Rule: The words are saved when ~/.claude/dude is a file

    @roster:roostjam
    Scenario: Before a compaction the words are saved when ~/.claude/dude is a file, not a folder
      * > cat ~/.claude/dude
        """
        not a folder
        """
      * > dude recap < ~/precompactwords.json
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
