Feature: Mv fork
  Mv of a fork gives it a new name or a new dom, and its parent stays as it is.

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

    @roster:removedfree @claude:trusts_fig
    Scenario: A fork keeps its CLAUDE.md as a dude of its own
      * > cd ~/fig
      * > dude rm dude
        | removed: dude |
      * > echo "my own words" >> ~/.claude/dude/forks/7f1a2b62-3000-4000-8000-000000003002/CLAUDE.md
      * > dude "dude ⑂ feat" mv kat
        | dude ⑂ feat is kat now |
      * > cat ~/fig/.claude/dudes/kat/CLAUDE.md
        """
        You are kat.
        my own words
        """

  Rule: A fork moves by its fork name

    @roster:moving
    Scenario: A fork moves by its fork name
      * > dude fork dew mv plum
        | moved wren ⑂ dew: ~/dom/fig  🔴 → ~/dom/plum  🎳 |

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
