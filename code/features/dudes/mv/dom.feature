Feature: Mv dom
  Mv puts a dude in another dom and shows the old and the new folder.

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

  Rule: The words dom and fork say where the dude goes

    @roster:moving
    Scenario: The words dom and fork say where the dude goes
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

  Rule: After a clear a dude moves with its new log

    @roster:clearing
    Scenario: After a clear a dude moves with its new log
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
      * > jq -r .message ~/.claude/projects/fig/7d3e9a10-4000-4000-8000-000000000002.jsonl
        """
        after clear
        """

  Rule: A dude that is in the dom already does not change

    @roster:moving
    Scenario: A dude that is in the dom already does not change
      * > dude wren mv fig
        """
        wren is in fig already
        """

  @roster:renaming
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

  Rule: A mv that stopped ends when it is typed again

    @roster:halfnotes
    Scenario: The first mv stopped after kat got the notes, so the same mv again ends it
      * > dude "otter ⑂ kit" mv kat
        | otter ⑂ kit is kat now |
      * > dude kat local
        | task: write the sheet |

    @roster:halfwren
    Scenario: The first mv stopped after the folder moved, so the same mv again ends it
      * > dude otter mv wren
        | otter is wren now |
      * > dude wren local
        | task: feed the otter |

    @roster:halffog
    Scenario: The first mv stopped before the list of dudes had the new name, so the same mv again ends it
      * > dude "otter ⑂ kit" mv fog dom plum
        """
        otter ⑂ kit is fog now
        moved fog: ~/dom/fig  🔴 → ~/dom/plum  🔴
        """
      * > dude fog local
        | task: write the sheet |

  @roster:renaming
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

  Rule: Mv of more than one dude to a dom is refused

    @roster:moving
    Scenario Outline: Mv of more than one dude to a dom is refused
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

  Rule: A dom without mv says how to move

    @roster:renaming
    Scenario: A dom without mv says how to move
      * > dude otter dom plum
        | move it with: dude otter mv dom plum |

    @roster:renaming
    Scenario: A dom without mv says how to move for a role
      * > dude oak dom plum
        | move it with: dude oak mv dom plum |
