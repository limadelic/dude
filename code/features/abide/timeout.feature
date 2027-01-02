@roster:figforks
Feature: Timeout
  A minion is the helper that a dude sends to do a job.
  Timeout sets the minutes that the job can run: 5 by default, the time of its dom, or the time of the dude, which wins.

  Rule: A dude with no time of its own gets the default

    Scenario: With nothing set the time is 5 minutes
      * > dude timeout
        | 5 default |
      * > dude otter timeout
        | 5 default |

    Scenario: The default holds for each dude with no time of its own
      * > dude timeout 7
        | 7 default |
      * > dude dom plum timeout
        | 7 default |

  Rule: A dom time holds for its dudes, a dude time wins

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

  Rule: Off takes the time away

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

  Rule: The time stays after the hooks go in

    Scenario: The time stays after the hooks go in
      * > dude timeout 7
        | 7 default |
      * > dude hooks on
        | hooks are on |
      * > dude timeout
        | 7 default |

  Rule: A rename moves the time with the dude

    Scenario: A rename moves the time of the dude
      * > dude otter timeout 3
        | 3 otter |
      * > jq -r '.timeout.dudes | keys[]' ~/.claude/dude/settings.json
        """
        otter
        """
      * > dude otter mv beaver
        | otter is beaver now |
      * > dude beaver timeout
        | 3 beaver |
      * > jq -r '.timeout.dudes | keys[]' ~/.claude/dude/settings.json
        """
        beaver
        """

    @roster:walters
    Scenario: The time of the live walter goes with it to the name sage, not to the removed walter1
      * > dude walter timeout 3
        | 3 walter |
      * > jq -r '.timeout.dudes | keys[]' ~/.claude/dude/settings.json
        """
        walter
        """
      * > dude walter mv sage
        | walter is walter1 now |
        | walter is sage now |
      * > dude sage timeout
        | 3 sage |
      * > jq -r '.timeout.dudes | keys[]' ~/.claude/dude/settings.json
        """
        sage
        """
      * > dude walter timeout
        | no dude named walter |

  Rule: A wrong word is refused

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
