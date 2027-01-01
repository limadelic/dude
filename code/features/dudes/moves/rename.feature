@roster:renaming
Feature: Mv gives a dude a new name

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

  Scenario: A dude with a new name turns off and on
    * > dude otter mv wren
      | otter is wren now |
    * > dude wren off
      | off: wren |
    * > dude wren on
      | on: wren |

  Scenario: A parked dude that is renamed comes back
    * > dude otter off
      | off: otter |
    * > dude otter mv wren
      | otter is wren now |
    * > dude wren on
      | on: wren |

  Scenario: A fork alone gets the name as typed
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

  Scenario Outline: A name that is taken changes nothing
    * > dude otter mv <name>
      |        |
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

  Scenario: A set of more than one dude gets no new name
    * > dude dom plum mv wren
      | one name for 2 dudes |
    * > dude dom plum
      """
      🎳 plum
        crow
        jay
      """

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

  @roster:clearing
  Scenario: A cleared dude is renamed by the session of now
    * > dude lark mv robin
      | lark is robin now |
    * > grep -c robin ~/.claude/jobs/7d3e9a10/state.json
      """
      1
      """

  @roster:folders
  Scenario: A dude in a dom with no label keeps its name
    * > dude elm.wren mv crow
      | no label for elm |
    * > dude dom elm
      """
      elm
        ~elm.wren
      """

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
