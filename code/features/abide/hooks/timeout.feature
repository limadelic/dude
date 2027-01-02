@roster:figforks
Feature: The time of a minion

  Scenario: With nothing set the time is 5 minutes
    * > dude timeout
      | 5 default |
    * > dude otter timeout
      | 5 default |

  Scenario: The time of a dom holds for its dudes
    * > dude dom fig timeout 10
      | 10 dom fig |
    * > dude otter timeout
      | 10 dom fig |
    * > dude crow timeout
      | 5 default |

  Scenario: The time of a dude wins over its dom
    * > dude dom fig timeout 10
      | 10 dom fig |
    * > dude otter timeout 3
      | 3 otter |
    * > dude timeout otter
      | 3 otter |

  Scenario: The default holds for the rest
    * > dude timeout 7
      | 7 default |
    * > dude dom plum timeout
      | 7 default |

  Scenario: Off takes the time of a dude, a dom or the default away
    * > dude dom fig timeout 10
      | 10 dom fig |
    * > dude otter timeout 3
      | 3 otter |
    * > dude otter timeout off
      | 10 dom fig |
    * > dude dom fig timeout off
      | 5 default |
    * > dude timeout 7
      | 7 default |
    * > dude timeout off
      | 5 default |
    * > dude crow timeout off
      | 5 default |

  Scenario: The time stays after the hooks go in
    * > dude timeout 7
      | 7 default |
    * > dude hooks on
      | hooks are on |
    * > dude timeout
      | 7 default |

  Scenario: A rename moves the time of the dude
    * > dude otter timeout 3
      | 3 otter |
    * > dude otter mv beaver
      | otter is beaver now |
    * > dude beaver timeout
      | 3 beaver |
    * > jq . ~/.claude/dude/settings.json
      """
      {
        "timeout": {
          "dudes": {
            "beaver": 3
          }
        }
      }
      """

  @roster:walters
  Scenario: The live walter keeps its time when the removed one is set aside
    * > dude walter timeout 3
      | 3 walter |
    * > dude walter mv sage
      """
      walter is walter1 now
      walter is sage now
      """
    * > jq . ~/.claude/dude/settings.json
      """
      {
        "timeout": {
          "dudes": {
            "sage": 3
          }
        }
      }
      """

  Scenario Outline: <words> is refused
    * > dude <words>
      | <line> |

    Examples:
      | words                | line                          |
      | gecko timeout 5      | no dude named gecko           |
      | timeout gecko        | no dude named gecko           |
      | dom gecko timeout 5  | unknown dom: gecko            |
      | otter timeout 0      | Usage: dude FILTERS [COMMAND] |
      | otter timeout five   | Usage: dude FILTERS [COMMAND] |
      | dom fig timeout 0    | Usage: dude FILTERS [COMMAND] |
      | dom fig timeout five | Usage: dude FILTERS [COMMAND] |
      | ls timeout 5         | Usage: dude FILTERS [COMMAND] |
