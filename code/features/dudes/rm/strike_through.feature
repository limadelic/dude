Feature: Strike through

  Rule: Rm of a removed dude takes it out of ls for good

    @roster:homeless
    Scenario: Rm takes a removed dude with no dom out of ls, its files stay
      * > dude ls
        | no dudes yet, start with: dude yolo |
      * > dude walter rm
        | removed: walter |
      * > dude ls
        | no dudes yet, start with: dude yolo |
      * > ls ~/lane/.claude/dudes/walter
        | notes.md |

    @roster:crowded
    Scenario: Rm takes a removed dude of a dom out of the dom
      * > dude dom fig
        | finch |
      * > dude heron rm
        | removed: heron |
      * > dude dom fig
        """
        🔴 fig
          fig.oak
          ~finch
          otter
          otter ⑂ dew
          reed
        """

    @roster:strikefork
    Scenario: Rm takes a removed dude and its removed fork out of ls
      * > dude ls
        | 1  reed |
      * > dude walter rm
        | removed: walter |
      * > dude ls
        """
          ~1  reed
        """
      * > dude walter off
        """
        walter is removed, bring it back with: dude walter on
        """

    @roster:retired
    Scenario: A second rm takes a struck dude out of ls for good
      * > dude otter rm
        | removed: otter |
      * > dude otter rm
        | otter is removed, bring it back with: dude otter on |
      * > dude ls otter
        | otter is removed, bring it back with: dude otter on |

  Rule: A second rm of a dude that rm took out fails

    @roster:homeless
    Scenario: A second rm of a dude that rm took out fails
      * > dude walter rm
        | removed: walter |
      * > dude walter rm
        | no dudes yet, start with: dude yolo |
