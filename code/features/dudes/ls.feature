Feature: Ls
  A dude that runs is live, twins are live sessions with the same name, and a stray is a session in a folder that is no dom.
  Ls lists the dudes under their doms, with a number for each.

  Rule: A bare ls numbers each dude under its dom

    @roster:finches
    Scenario: A bare ls numbers each dude across the doms
      * > dude ls
        | 🎳 plum       |
        | 1  plum       |
        | 2  plum.finch |
        | 3  otter      |
        | 🔴 fig        |
        | 4  fig        |
        | 5  fig.finch  |
        | 6  fig.heron  |

  Rule: Ls with a name has no numbers

    @roster:finches
    Scenario: Ls with a name has no numbers
      * > dude ls otter
        | 🎳 plum |
        | otter   |

  Rule: A star keeps its dudes under their doms

    @roster:finches
    Scenario: A star keeps the finch dudes under their doms
      * > dude ls *finch
        | 🎳 plum     |
        | plum.finch |
        | 🔴 fig      |
        | fig.finch  |

  Rule: A dude with no dom stands last, under no dom

    @roster:nodomboth @off:heron
    Scenario: Ls lists the dudes with no dom under the no dom heading, last
      * > dude ls
        """
        🎳 plum
          1  otter
        ❔ no dom
          2  finch
          3  heron
        """

    @roster:nodomwren
    Scenario: With doms, ls puts a new live session under no dom
      * > dude ls
        """
        ❔ no dom
          1  wren
        """

  Rule: With no doms the list has no heading

    @roster:nodom
    Scenario: Ls lists the dude with no dom and no heading
      * > dude ls
        """
          1  finch
        """

    @roster:nodomlive
    Scenario: With no doms, ls shows a new live session as a plain list
      * > dude ls
        """
          1  wren
        """

  Rule: Twins lists the sessions with the same name, and the strays

    @roster:doubled
    Scenario: Twins lists the sessions that share a name, and the strays
      * > dude twins
        """
        {
          "twins": [
            {
              "name": "plum.finch",
              "sessions": [
                {
                  "name": "plum.finch",
                  "sessionId": "5e7c0a10-0901-4000-8000-000000000901",
                  "pid": 4901,
                  "state": "idle",
                  "status": "idle",
                  "cwd": "~/plum",
                  "startedAt": 1796000000901,
                  "color": "red"
                },
                {
                  "name": "plum.finch",
                  "sessionId": "5e7c0a10-0902-4000-8000-000000000902",
                  "pid": 4902,
                  "state": "idle",
                  "status": "idle",
                  "cwd": "~/plum",
                  "startedAt": 1796000000902,
                  "color": null
                }
              ]
            }
          ],
          "strays": [
            {
              "name": "fig.lark",
              "sessionId": "5e7c0a10-0904-4000-8000-000000000904",
              "state": "idle",
              "cwd": "~/tmp/fig"
            }
          ]
        }
        """

  Rule: A filter with no match says 0 dudes

    @roster:finches
    Scenario: A filter with no match says 0 dudes
      * > dude ls *gecko*
        | 0 dudes |

    @roster:keyed
    Scenario: A roster with the dudes key lists its finch dudes
      * > jq -r 'keys[]' ~/.claude/dude/roster.json
        | dudes |
        | doms |
      * > dude ls *finch
        | 🎳 plum     |
        | plum.finch |
        | 🔴 fig      |
        | fig.finch  |

  Rule: With no dude at all ls says how to start

    @roster:none
    Scenario: Ls with no dude at all says to start with yolo
      * > dude ls
        | no dudes yet, start with: dude yolo |

    @roster:none @settings:yes
    Scenario: Ls with no dude and the yes says to make one
      * > dude ls
        | no dudes yet, make one with: dude new |

  Rule: A folder that dude can not read says what to type to open it

    @roster:finches
    Scenario: A ~/.claude that dude can not read says what to type, and that opens it
      * > chmod u-rwx ~/.claude
      * > dude ls
        | no access to ~/.claude, type: chmod u+rwX |
      * > chmod u+rwX ~/.claude
      * > dude ls
        | 🎳 plum |
        | 1  plum |

  Rule: Ls rm N removes the dude with that number

    @roster:rmnumber
    Scenario: Ls rm 1 takes out plum and no other dude
      * > dude ls rm 1
        """
        removed: plum
        """
      * > dude ls
        """
        🎳 plum
          1  Maple attic disk full
          2  otter
          3  otter ⑂ feat
        """

    @roster:rmnumber
    Scenario: Ls rm 4 takes out a fork of the list
      * > dude ls rm 4
        """
        removed: otter ⑂ feat
        """
      * > dude ls
        """
        🎳 plum
          1  plum
          2  Maple attic disk full
          3  otter
        """

    @roster:removedlive
    Scenario: Ls rm 1 takes the only dude off the list and no dude is left
      * > dude ls
        """
          1  dude
        """
      * > dude ls rm 1
        """
        off the list: dude
        """
      * > dude ls
        | no dudes yet, start with: dude yolo |

  Rule: Ls rm N takes a session that is no dude off the list, it is not removed

    @roster:rmnumber
    Scenario: Ls rm 2 takes a plain session off the list and it stays off
      * > dude ls
        | 🎳 plum                   |
        | 1  plum                   |
        | 2  Maple attic disk full  |
        | 3  otter                  |
        | 4  otter ⑂ feat           |
      * > dude ls rm 2
        """
        off the list: Maple attic disk full
        """
      * > dude ls
        """
        🎳 plum
          1  plum
          2  otter
          3  otter ⑂ feat
        """

    @roster:rmnumber
    Scenario: Ls rm 2 takes a session with a space off the list
      * > dude ls rm 2
        """
        off the list: Maple attic disk full
        """
      * > dude ls
        """
        🎳 plum
          1  plum
          2  otter
          3  otter ⑂ feat
        """

    @roster:offonly
    Scenario: Ls rm 1 takes a plain session off the list when there is no list of dudes
      * > dude ls
        | 1  Maple attic disk full |
        | 2  crow                  |
      * > dude ls rm 1
        | off the list: Maple attic disk full |
      * > dude ls
        | 1  crow |

  Rule: Ls rm with more numbers takes each off the list

    @roster:rmnumber
    Scenario: Ls rm 1 3 takes out two, the one between stays
      * > dude ls rm 1 3
        """
        removed: plum
        removed: otter
        """
      * > dude ls
        """
        🎳 plum
          1  Maple attic disk full
          2  otter ⑂ feat
        """

    @roster:rmtwin
    Scenario: Ls rm 1 2 takes out both open sessions with one title
      * > dude ls
        | 1  crow |
        | 2  crow |
      * > dude ls rm 1 2
        | off the list: crow |
        | off the list: crow |
      * > dude ls
        | no dudes yet, start with: dude yolo |

  Rule: A number typed two times counts one time

    @roster:rmnumber
    Scenario: Ls rm 2 2 takes one row out, the same number counts one time
      * > dude ls rm 2 2
        | off the list: Maple attic disk full |
      * > dude ls
        | 🎳 plum         |
        | 1  plum         |
        | 2  otter        |
        | 3  otter ⑂ feat |

  Rule: -rm brings back a session that ls rm took off

    @roster:rmnumber
    Scenario: Ls rm 2 then -rm of its name shows the session on the list again
      * > dude ls rm 2
        | off the list: Maple attic disk full |
      * > dude "Maple attic disk full" -rm
        | back: Maple attic disk full |
      * > dude ls
        """
        🎳 plum
          1  plum
          2  Maple attic disk full
          3  otter
          4  otter ⑂ feat
        """

    @roster:rmnumber
    Scenario: After ls rm 2, -rm before the name shows the session again
      * > dude ls rm 2
        | off the list: Maple attic disk full |
      * > dude -rm "Maple attic disk full"
        | back: Maple attic disk full |

    @roster:removedlive
    Scenario: -rm of a name puts the session on the list again
      * > dude ls
        """
          1  dude
        """
      * > dude ls rm 1
        | off the list: dude |
      * > dude -rm dude
        | back: dude |
      * > dude ls
        """
          1  dude
        """

  Rule: A number that is no row takes nothing out

    @roster:rmnumber
    Scenario: Ls rm 2 9 takes nothing out when one number is not a row
      * > dude ls rm 2 9
        | no dude 9 |
      * > dude ls
        | 🎳 plum                   |
        | 1  plum                   |
        | 2  Maple attic disk full  |
        | 3  otter                  |
        | 4  otter ⑂ feat           |

    @roster:rmnumber
    Scenario: Ls rm 9 names no row and takes nothing out
      * > dude ls rm 9
        | no dude 9 |
      * > dude ls otter
        | 🎳 plum |
        | otter   |

    @roster:removedlive
    Scenario: Ls rm 2 on a missing row says no dude 2 and the dude stays
      * > dude ls rm 2
        """
        no dude 2
        """
      * > dude ls
        """
          1  dude
        """

  Rule: A name that is no dude is refused

    @roster:finches
    Scenario: A name that is no dude is refused
      * > dude ls gecko
        | no dude named gecko |

  Rule: A name that two live sessions have is refused

    @roster:twins
    Scenario: Rm of a name that two live sessions have is refused
      * > dude rm dude
        | more than one dude named dude |

    @roster:twins
    Scenario: Off of a name that two live sessions have is refused
      * > dude off
        | more than one dude named dude |

    @roster:twins
    Scenario: Color of a name that two live sessions have is refused
      * > dude color green
        | more than one dude named dude |

  Rule: Twins says so when claude is not there

    @roster:doubled @claude:none
    Scenario: With no claude on the path it says so
      * > dude twins
        | claude is not on PATH, install it from https://code.claude.com and open a new terminal |
