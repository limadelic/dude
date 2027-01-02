Feature: Recap
  A compaction is when Claude Code makes the talk of a session short; before it, recap saves the words of the human in the local, and after it, recap says where the local is and its cap, the size limit.
  Claude Code runs dude recap by a hook, and no person types it.

  Rule: After a compaction the local says where it is and the cap

    @roster:roosts
    Scenario: After a compaction, dude recap and dude recap line print the same lines
      * > dude recap < ~/recap.json
        | Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.md. |
        | Tidy the whole local with dude set KEY WORDS |
        | dude set KEY off cuts a line |
        | 40 lines and 6 KB at most |
        | Never cut or reword the riley line. |
      * > dude recap line < ~/recap.json
        | Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.md. |
        | Tidy the whole local with dude set KEY WORDS |
        | dude set KEY off cuts a line |
        | 40 lines and 6 KB at most |
        | Never cut or reword the riley line. |

    @roster:roosts
    Scenario: dude local after a compaction prints where the local is, how to tidy it and the cap
      * > dude local < ~/compact.json
        | Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.md. |
        | Tidy the whole local with dude set KEY WORDS |
        | dude set KEY off cuts a line |
        | 40 lines and 6 KB at most |
        | Never cut or reword the riley line. |

  @roster:roosts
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

  @roster:roosts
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

  @roster:roosts
  Rule: The words are saved when ~/.claude/dude is a file and not a folder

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

  @roster:roosts
  Rule: A compaction keeps only the path of the local

    Scenario: Before a compaction, local prints only the path of the local
      * > dude local < ~/precompact.json
        """
        The local at ~/dune/.claude/dudes/sage/CLAUDE.local.md holds all state. Keep only this path.
        """

  Rule: A dude with a New section is told to merge it

    @roster:roostfat
    Scenario: After a compaction a local with a New section is told to merge it and to tidy it
      * > cat ~/dune/.claude/dudes/sage/CLAUDE.local.md
        """
        ## Rules
        - rug1: it ties the room
        - rug2: it ties the room
        - rug3: it ties the room
        - rug4: it ties the room
        - rug5: it ties the room
        - rug6: it ties the room
        - rug7: it ties the room
        - rug8: it ties the room
        - rug9: it ties the room
        - rug10: it ties the room
        - rug11: it ties the room
        - rug12: it ties the room
        - rug13: it ties the room
        - rug14: it ties the room
        - rug15: it ties the room
        - rug16: it ties the room
        - rug17: it ties the room
        - rug18: it ties the room
        - rug19: it ties the room
        - rug20: it ties the room
        - rug21: it ties the room
        - rug22: it ties the room
        - rug23: it ties the room
        - rug24: it ties the room
        - rug25: it ties the room
        - rug26: it ties the room
        - rug27: it ties the room
        - rug28: it ties the room
        - rug29: it ties the room
        - rug30: it ties the room
        - rug31: it ties the room
        - rug32: it ties the room
        - rug33: it ties the room
        - rug34: it ties the room
        - rug35: it ties the room
        - rug36: it ties the room
        - rug37: it ties the room
        - rug38: it ties the room
        - rug39: it ties the room
        ## New
        - bowl on Tuesday
        """
      * > dude recap < ~/recap.json
        | Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.md. |
        | It is 42 lines and 1.1 KB |
        | Merge its New section into Todo and Rules |
        | remove the New section and its heading |
        | tidy the whole local with dude set KEY WORDS |
        | dude set KEY off cuts a line |
        | 40 lines and 6 KB at most |
        | Never cut or reword the riley line. |

    @roster:roostfat
    Scenario: A prompt over the cap orders the tidy again
      * > dude recap < ~/prompt.json
        | Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.md. It is 42 lines and 1.1 KB. |
        | Merge its New section into Todo and Rules, remove the New section and its heading, |
        | then tidy the whole local with dude set KEY WORDS, dude set KEY off cuts a line: |
        | one short line per key, cut what is done or old, |
        | move the details of a dude to its local, 40 lines and 6 KB at most. |
        | Never cut or reword the riley line. |

  Rule: A fork gets the local of the fork

    @roster:roostfork
    Scenario: A fork after a compaction gets the local of the fork
      * > dude recap < ~/recapfork.json
        | Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.ember.md (fork of sage). |
        | Your parent's local is not yours. |
        | Tidy the whole local with dude set KEY WORDS, dude set KEY off cuts a line: |
        | one short line per key, cut what is done or old, |
        | move the details of a dude to its local, 40 lines and 6 KB at most. |
        | Never cut or reword the riley line. |

  Rule: At each prompt, a local under the cap gives only its path

    @roster:roosts
    Scenario: A prompt under the cap says only where the local is
      * > dude recap < ~/prompt.json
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

  Rule: A word after recap gives its usage

    @roster:roosts
    Scenario Outline: A word after recap gives its usage, for <word>
      * > dude recap <word>
        """
        dude recap  # Before a compact, save what you typed in the local (dude hooks on runs it)
        """

      Examples:
        | word  |
        | donny |
        | nope  |

    @roster:roosts
    Scenario: Recap guard prints nothing
      * > dude recap donny
        """
        dude recap  # Before a compact, save what you typed in the local (dude hooks on runs it)
        """
      * > dude recap guard
