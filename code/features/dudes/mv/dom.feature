Feature: Dom

  Rule: Mv puts the dude in the dom and shows both folders

    @roster:moving
    Scenario: Move puts the dude in the dom and shows the old and the new folder
      * > dude wren mv plum
        | moved wren: ~/dom/fig  🔴 → ~/dom/plum  🎳 |
      * > dude ls
        """
        🎳 plum
          1  wren
          2  wren ⑂ dew
        """
      * > dude wren mv plum
        | wren is in plum already |

    @roster:moving
    Scenario: A dude that moves there and back
      * > dude wren mv plum
        | moved wren: ~/dom/fig  🔴 → ~/dom/plum  🎳 |
      * > dude wren mv fig
        | moved wren: ~/dom/plum  🎳 → ~/dom/fig  🔴 |
      * > dude wren mv plum
        | moved wren: ~/dom/fig  🔴 → ~/dom/plum  🎳 |

  Rule: A name with spaces needs no quotes

    @roster:moving
    Scenario: A name with spaces needs no quotes
      * > dude wren ⑂ dew mv plum
        | moved wren ⑂ dew: ~/dom/fig  🔴 → ~/dom/plum  🎳 |
      * > dude wren mv plum
        | moved wren: ~/dom/fig  🔴 → ~/dom/plum  🎳 |

  Rule: A fork moves by its fork name

    @roster:moving
    Scenario: A fork moves by its fork name
      * > dude fork dew mv plum
        | moved wren ⑂ dew: ~/dom/fig  🔴 → ~/dom/plum  🎳 |

  Rule: The words dom and fork name the place

    @roster:moving
    Scenario: The words dom and fork name the place
      * > dude forks wren* mv dom fig fork feat
        | moved wren ⑂ dew: ~/dom/fig  🔴 → ~/dom/fig ⑂ feat |
      * > dude dom fig ⑂ feat
        | wren ⑂ dew |

  Rule: A forked dom is a place of its own

    @roster:moving
    Scenario: A forked dom with the folder of its parent is a new place
      * > dude wren mv fig ⑂ feat
        | moved wren: ~/dom/fig  🔴 → ~/dom/fig ⑂ feat |
      * > dude ls
        """
        fig ⑂ feat
          1  wren
          2  wren ⑂ dew
        """

  Rule: The first line of CLAUDE.md names the new dom

    @roster:renaming
    Scenario: The first line of CLAUDE.md names the new dom
      * > dude otter mv plum
        | moved otter: ~/dom/fig  🔴 → ~/dom/plum  🎳 |
      * > cat ~/fig/.claude/silos/otter/CLAUDE.md
        """
        You are otter, a solo of plum.
        """

    @roster:renaming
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

  Rule: A dude with no dom gets the dom

    @roster:nodomplum
    Scenario: Mv to a dom gives a dude with no dom that dom
      * > dude finch mv plum
        | moved finch: no dom → 🎳 plum |
      * > dude dom plum
        """
        🎳 plum
          finch
          otter
        """

  Rule: A cleared dude moves with the log of the session of now

    @roster:clearing
    Scenario: A cleared dude moves with the log of the session after its clear
      The old session of lark is 7d3e9a10-4000-4000-8000-000000000001, the sessionId of its job state before the clear.
      The new session of lark is 7d3e9a10-4000-4000-8000-000000000002, the resumeSessionId of the same job state; its log is the file in projects/fig with the text after clear.
      The job folder 7d3e9a10 is the job of lark.
      * > ls ~/.claude/projects/fig
        """
        7d3e9a10-4000-4000-8000-000000000002.jsonl
        """
      * > dude lark mv plum
        | moved lark: ~/dom/fig  🔴 → ~/dom/plum  🎳 |
      * > cat ~/.claude/jobs/7d3e9a10/state.json
        | 7d3e9a10-4000-4000-8000-000000000002.jsonl |
      * > cat ~/.claude/projects/fig/7d3e9a10-4000-4000-8000-000000000002.jsonl
        | after clear |

  Rule: A removed fork stays behind

    @roster:moving @roster:leftfork
    Scenario: A removed fork stays behind and gets no line of its own
      * > dude wren mv plum
        """
        moved wren: ~/dom/fig  🔴 → ~/dom/plum  🎳
        """
      * > dude dom plum
        """
        🎳 plum
          ~wren
        """

  Rule: A dom without mv says how to move

    @roster:moving @roster:renaming
    Scenario: A dom without mv says how to move
      * > dude otter dom plum
        | move it with: dude otter mv dom plum |

    @roster:moving @roster:renaming
    Scenario: A dom without mv says how to move for a role
      * > dude oak dom plum
        | move it with: dude oak mv dom plum |

  Rule: A dude that is in the dom already does not change

    @roster:moving
    Scenario: A dude that is in the dom already does not change
      * > dude wren mv fig
        """
        wren is in fig already
        """

  Rule: An unknown dude or dom changes nothing

    @roster:moving
    Scenario: An unknown dude fails with its name
      * > dude gecko mv plum
        | no dude named gecko |

    @roster:moving
    Scenario: A dom that does not exist changes nothing
      * > dude wren mv dom gecko
        | unknown dom: gecko |
      * > dude dom fig
        """
        🔴 fig
          wren
          wren ⑂ dew
        """

    @roster:moving
    Scenario: A dude cannot move into a removed dom
      * > dude dom fig rm
        | removed: 🔴 fig      |
        | removed: wren       |
        | removed: wren ⑂ dew |
      * > dude wren mv dom fig
        | dom fig is removed |
      * > dude dom fig
        | unknown dom: fig |

    @roster:renaming
    Scenario: A refused move keeps the first line
      * > dude otter mv dom gecko
        | unknown dom: gecko |
      * > cat ~/fig/.claude/silos/otter/CLAUDE.md
        """
        You are otter, a solo of fig.
        """

  Rule: An off dude or fork stops the move before any write

    @roster:moving @roster:offfork
    Scenario: An off fork stops the move before any write
      * > dude wren mv plum
        | wren ⑂ dew is off |
      * > dude dom fig
        """
        🔴 fig
          ~wren
        """

    @roster:moving @roster:switched
    Scenario: An off dude stops the move before any write
      * > dude wren mv elm
        | wren is off |
      * > dude dom plum
        """
        🎳 plum
          ~finch
          gull
          heron
          otter
          tern
          wren
        """

  Rule: Mv refuses everybody and moves nothing

    @roster:moving
    Scenario Outline: Move refuses a set that is everybody and moves nothing
      * > dude <words>
        | that means more than one dude: name one |
      * > dude dom fig
        | wren |
      * > dude dom plum

      Examples:
        | words                  |
        | ls mv dom plum         |
        | ls mv plum             |
        | * mv dom plum          |
        | ls -*wren* mv dom plum |
        | ls -color mv dom plum  |
