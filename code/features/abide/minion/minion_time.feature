Feature: A minion and its time

  @minion @roster:stops @jobs:old_minion
  Scenario: A minion older than 5 minutes cannot run more commands
    * > ls
      | time is up: one Read is free, then stop and report what is done and what is left |

  @minion @roster:stops @jobs:old_minion
  Scenario: A minion older than 5 minutes can still send a message to its dude
    * > SendMessage(to dune.sage)
      | allowed |

  @minion @roster:stops
  Scenario: A minion with no log can do the work
    * > echo no log yet
      | no log yet |

  @minion @roster:domtime @jobs:old_minion
  Scenario: A minion with time left on its dom can run commands
    * > echo still on
      | still on |

  @minion @roster:dudetime @jobs:old_minion
  Scenario: A minion whose dude has no time left cannot run commands
    * > cat notes.md
      | time is up: one Read is free, then stop and report what is done and what is left |

  @minion @roster:stops @jobs:old_minion
  Scenario: A minion past its time can read one result, not a second one
    * > Read(/tmp/result.md)
      | allowed |
    * > Read(/tmp/other.md)
      | time is up: one Read is free, then stop and report what is done and what is left |
