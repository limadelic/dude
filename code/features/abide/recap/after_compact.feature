Feature: After compact

  Rule: After a compaction the local says where it is and the cap

    @roster:roosts
    Scenario: dude local after a compaction prints where the local is, how to tidy it and the cap
      * > dude local < ~/compact.json
        | Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.md. |
        | Tidy the whole local with dude set KEY WORDS |
        | dude set KEY off cuts a line |
        | 40 lines and 6 KB at most |
        | Never cut or reword the riley line. |

    @roster:roosts
    Scenario: dude recap and dude recap line, its default, print the same lines after a compaction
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

  Rule: A dude with a New section is told to merge it

    @roster:roosts @roster:roostfat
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

  Rule: A fork gets the local of the fork

    @roster:roostfork
    Scenario: A fork after a compaction gets the local of the fork
      * > dude recap < ~/recapfork.json
        | Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.ember.md (fork of sage). |
        | Your parent's local is not yours. |
        | Tidy the whole local with dude set KEY WORDS |
        | dude set KEY off cuts a line |
        | 40 lines and 6 KB at most |
        | Never cut or reword the riley line. |

  Rule: With a local under the cap a prompt gives only its path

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
