Feature: Mv name
  Mv gives a dude a new name, with its forks and its files.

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

  Rule: A dude with no dom gets the new name

    @roster:nodom
    Scenario: Mv with a new name renames a dude with no dom
      * > dude finch mv wren
        | finch is wren now |
      * > dude ls wren
        """
          wren
        """

  Rule: After a clear a dude can get a new name

    @roster:clearing
    Scenario: After a clear a dude can get a new name
      * > dude lark mv robin
        | lark is robin now |
      * > jq . ~/.claude/jobs/7d3e9a10/state.json
        | "name": "robin" |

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
      * > jq '.silos["bay.reed ⑂ tide"]' ~/.claude/dude/roster.json
        """
        {
          "id": "7f1a2b3c-0206-4000-8000-000000000206",
          "emoji": "🌊",
          "dom": "bay",
          "fork": "tide",
          "parent": "bay.reed"
        }
        """
      * > dude bay.reed ⑂ tide mv tern dom reef
        | no label for reef |
      * > dude dom bay
        """
        bay
          ~bay.reed
        """
      * > jq '.silos["bay.reed ⑂ tide"]' ~/.claude/dude/roster.json
        """
        {
          "id": "7f1a2b3c-0206-4000-8000-000000000206",
          "emoji": "🌊",
          "dom": "bay",
          "fork": "tide",
          "parent": "bay.reed"
        }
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
