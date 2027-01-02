Feature: Name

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

    @roster:renaming @roster:forkmv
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

    @roster:renaming @roster:forkmv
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

    @roster:renaming @roster:clearing
    Scenario: After a clear a dude can get a new name
      * > dude lark mv robin
        | lark is robin now |
      * > grep -c robin ~/.claude/jobs/7d3e9a10/state.json
        """
        1
        """

  Rule: A fork with a new name keeps its task

    @roster:renaming @roster:plainfork
    Scenario: A fork of a dude with no dom moves its task to the plain name
      * > dude "api ⑂ kit" set task write the sheet
      * > dude "api ⑂ kit" mv kat
        | api ⑂ kit is kat now |
      * > dude kat set plan ship it
      * > dude kat local
        | task: write the sheet |
        | plan: ship it |

    @roster:renaming @roster:removedparent
    Scenario: A fork of a removed dude moves its task to the plain name
      * > dude "api ⑂ kit" mv kat
        | api ⑂ kit is kat now |
      * > dude kat local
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

    @roster:renaming @roster:folders
    Scenario: A dude in a dom with no label keeps its name
      * > dude elm.wren mv crow
        | no label for elm |
      * > dude dom elm
        """
        elm
          ~elm.wren
        """
