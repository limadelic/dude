Feature: Stopped move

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
    Scenario: The first mv stopped before the roster had the new name, so the same mv again ends it
      * > dude "otter ⑂ kit" mv fog dom plum
        """
        otter ⑂ kit is fog now
        moved fog: ~/dom/fig  🔴 → ~/dom/plum  🔴
        """
      * > dude fog local
        | task: write the sheet |
