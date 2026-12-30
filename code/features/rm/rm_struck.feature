Feature: Rm takes a removed dude out of ls for good

  @roster:homeless
  Scenario: Rm takes a removed dude with no dom out of ls, its files stay
    * > dude ls
      | ~1  walter |
    * > dude walter rm
      | removed: walter |
    * > dude ls
      | no dudes yet, start with: dude yolo |
    * > ls ~/lane/.claude/dudes/walter
      | notes.md |

  @roster:crowded
  Scenario: Rm takes a removed dude of a dom out of the dom
    * > dude dom fig
      | ~heron |
    * > dude heron rm
      | removed: heron |
    * > dude dom fig
      | otter |
      | reed  |

  @roster:strikefork
  Scenario: Rm takes a removed dude and its removed fork out of ls
    * > dude ls
      | ~2  walter |
      | 1  reed |
    * > dude walter rm
      | removed: walter |
    * > dude ls
      | reed |
    * > cat ~/.claude/dude/roster.json
      """
      {
        "dudes": {
          "reed": {
            "id": "7f1a2b80-3000-4000-8000-000000003020",
            "type": "solo"
          }
        },
        "doms": {}
      }
      """

  @roster:homeless
  Scenario: A second rm of a dude that rm took out fails
    * > dude walter rm
      | removed: walter |
    * > dude walter rm
      | no dudes yet, start with: dude yolo |

  @roster:retired
  Scenario: A second rm takes a struck dude out of ls for good
    * > dude otter rm
      | removed: otter |
    * > dude otter rm
      | removed: otter |
    * > dude ls otter
      | 0 dudes |
