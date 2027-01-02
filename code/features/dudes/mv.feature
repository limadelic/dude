Feature: Mv
  Mv gives a dude a new name, or puts it in another dom.
  A dude gets its new name from the label of its dom, a link in ~/dom with its name and its emoji.

  Rule: Mv gives a dude and its forks a new name

    @roster:renaming
    Scenario: A name that is no dom is the new name of the dude and its forks
      * > dude otter mv wren
        | otter is wren now |
      * > dude dom fig
        """
        🔴 fig
          fig.oak
          ~finch
          reed
          wren
          wren ⑂ dew
        """

    @roster:renaming
    Scenario Outline: Ls shows the new name of a dude in a dom
      * > dude <sentence>
        | otter is wren now |
      * > dude ls
        """
        🔴 fig
          1  fig.oak
          ~2  finch
          3  reed
          4  wren
          5  wren ⑂ dew
        🎳 plum
          6  crow
          7  jay
        """

      Examples:
        | sentence      |
        | otter mv wren |
        | mv otter wren |

  Rule: Mv puts the new name in the files of the dude

    @roster:reader
    Scenario: Mv puts the new name in the files that dude new wrote
      * > dude new walter
        | made: walter |
      * > dude walter mv walt
        | walter is walt now |
      * > cat .claude/dudes/walt/CLAUDE.md
        """
        You are walt.
        """
      * > cat .claude/dudes/walt/CLAUDE.local.md
        """
        # walt
        """

    @roster:reader
    Scenario: Mv puts the new name in the files of a dude with a fork
      * > dude new walter
        | made: walter |
      * > dude walter new fork kit
        | made: walter ⑂ kit |
      * > dude walter mv jeff
        | walter is jeff now             |
        | walter ⑂ kit is jeff ⑂ kit now |
      * > cat .claude/dudes/jeff/CLAUDE.md
        """
        You are jeff.
        """
      * > cat .claude/dudes/jeff/CLAUDE.local.md
        | ## Locals |
        | - kit:     |
        | # jeff     |

  Rule: A full name, or a role of one dude, takes the new name

    @roster:named
    Scenario: Mv after a full name gives that dude the new name
      * > dude kiwi mv finch
        | kiwi is finch now |
      * > dude dom plum
        """
        🎳 plum
          ~date
          ~eli
          ~finch
          ~heron
        """

    @roster:named
    Scenario: Mv after a role that is one dude gives that dude the new name
      * > dude birch mv sage
        | lime.birch is sage now |

  Rule: A renamed dude turns on by its new name

    @roster:renaming
    Scenario: A dude with a new name turns off and on
      * > dude otter mv wren
        | otter is wren now |
      * > dude wren off
        | off: wren |
      * > dude wren on
        | on: wren |

    @roster:renaming
    Scenario: An off dude that gets a new name comes back
      * > dude otter off
        | off: otter |
      * > dude otter mv wren
        | otter is wren now |
      * > dude wren on
        | on: wren |

  Rule: An idol gets a new name

    @roster:renaming
    Scenario: An idol gets a new name
      * > dude fig.oak mv fig.elm
        | fig.oak is fig.elm now |
      * > dude dom fig
        """
        🔴 fig
          fig.elm
          ~finch
          otter
          otter ⑂ dew
          reed
        """

  Rule: A fork gets a new name, its parent keeps its own

    @roster:renaming
    Scenario: A fork gets a new name, its parent keeps its own
      * > dude otter ⑂ dew mv otter ⑂ fog
        | otter ⑂ dew is otter ⑂ fog now |
      * > dude dom fig
        """
        🔴 fig
          fig.oak
          ~finch
          otter
          otter ⑂ fog
          reed
        """

  Rule: A dude with no dom gets the new name

    @roster:nodom
    Scenario: Mv with a new name renames a dude with no dom
      * > dude finch mv wren
        | finch is wren now |
      * > dude ls wren
        """
          wren
        """

  Rule: A live fork keeps its session when its parent is renamed

    @roster:forkmv
    Scenario: A live fork keeps its session when its parent gets a new name
      * > dude wren mv moss
        | wren is moss now             |
        | wren ⑂ fix is moss ⑂ fix now |
      * > dude forks
        """
        🔴 fig
          moss ⑂ fix
          otter ⑂ dew
        """

    @roster:forkmv
    Scenario: A live fork comes back with its parent's old name
      * > dude wren mv moss
        | wren is moss now             |
        | wren ⑂ fix is moss ⑂ fix now |
      * > dude moss mv wren
        | moss is wren now |
      * > dude forks
        """
        🔴 fig
          otter ⑂ dew
          wren ⑂ fix
        """

  Rule: After a clear a dude can get a new name

    @roster:clearing
    Scenario: After a clear a dude can get a new name
      * > dude lark mv robin
        | lark is robin now |
      * > grep -c robin ~/.claude/jobs/7d3e9a10/state.json
        """
        1
        """

  Rule: A fork with a new name keeps its task

    @roster:plainfork
    Scenario: A fork of a dude with no dom moves its task to the plain name
      * > dude "api ⑂ kit" set task write the sheet
      * > dude "api ⑂ kit" mv kat
        | api ⑂ kit is kat now |
      * > dude kat set plan ship it
      * > dude kat local
        | task: write the sheet |
        | plan: ship it |

    @roster:removedparent
    Scenario: A fork of a removed dude moves its task to the plain name
      * > dude "api ⑂ kit" mv kat
        | api ⑂ kit is kat now |
      * > dude kat local
        | task: write the sheet |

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
      * > cat ~/.claude/projects/fig/7d3e9a10-4000-4000-8000-000000000002.jsonl
        | after clear |

  Rule: A removed fork stays behind

    @roster:leftfork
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

  @roster:renaming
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

  @roster:renaming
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

  Rule: Mv with no good new name changes nothing

    @roster:named
    Scenario: Mv with two words that are no move changes nothing
      * > dude kiwi mv new name
        """
        Usage: dude FILTERS [COMMAND]
        """
      * > dude dom plum
        | ~kiwi |

    @roster:named
    Scenario: Mv with nothing after it changes nothing
      * > dude kiwi mv
        """
        Usage: dude FILTERS [COMMAND]
        """
      * > dude dom plum
        | ~kiwi |

    @roster:named
    Scenario: Mv of a name to itself changes nothing
      * > dude kiwi mv kiwi
        """
        kiwi is there already
        """
      * > dude dom plum
        | ~kiwi |

    @roster:named
    Scenario Outline: Mv to a bad new name changes nothing
      * > dude <sentence>
        """
        <output>
        """
      * > dude dom plum
        | ~kiwi |

      Examples:
        | sentence       | output                        |
        | kiwi mv rob-in | Usage: dude FILTERS [COMMAND] |
        | kiwi mv robin* | Usage: dude FILTERS [COMMAND] |
        | kiwi mv idol   | idol is a command, use @idol  |
        | kiwi mv off    | off is a command, use @off    |
        | kiwi mv -rm    | Usage: dude FILTERS [COMMAND] |

  Rule: A taken name changes nothing

    @roster:renaming
    Scenario Outline: A name that is taken changes nothing
      * > dude otter mv <name>
        | <name> |
      * > dude dom fig
        """
        🔴 fig
          fig.oak
          ~finch
          otter
          otter ⑂ dew
          reed
        """

      Examples:
        | name  |
        | reed  |
        | finch |
        | heron |
        | lark  |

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

  Rule: Mv of more than one dude changes nothing

    @roster:renaming
    Scenario: A set of more than one dude gets no new name
      * > dude dom plum mv wren
        | one name for 2 dudes |
      * > dude dom plum
        """
        🎳 plum
          crow
          jay
        """

    @roster:named
    Scenario: Mv after a role that is more than one dude changes nothing
      * > dude maple mv sage
        """
        more than one dude named maple: pear.maple, fig.maple
        """
      * > dude dom oak
        """
        🌰 oak
          ~fig.maple
          ~lime.birch
          ~pear.maple
          ~wren.egret
        """

    @roster:finches
    Scenario: A star that means two dudes gets no new name
      * > dude ls *finch mv gecko
        | one name for 2 dudes |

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

  Rule: A dude in a dom with no label keeps its name

    @roster:folders
    Scenario: A dude in a dom with no label keeps its name
      * > dude elm.wren mv crow
        | no label for elm |
      * > dude dom elm
        """
        elm
          ~elm.wren
        """

  @roster:renaming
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
    Scenario: An off fork stops the move, nothing changes
      * > dude wren mv plum
        | wren ⑂ dew is off |
      * > dude dom fig
        """
        🔴 fig
          ~wren
        """

    @roster:switched
    Scenario: An off dude stops the move, nothing changes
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

    @roster:offfork
    Scenario: An off fork stops the new name and dom, nothing changes
      * > dude wren mv sage dom plum
        | wren ⑂ dew is off |
      * > dude dom fig
        """
        🔴 fig
          ~wren
        """

  Rule: A dom without mv says how to move

    @roster:renaming
    Scenario: A dom without mv says how to move
      * > dude otter dom plum
        | move it with: dude otter mv dom plum |

    @roster:renaming
    Scenario: A dom without mv says how to move for a role
      * > dude oak dom plum
        | move it with: dude oak mv dom plum |
