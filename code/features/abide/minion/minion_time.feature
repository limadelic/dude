Feature: A minion and its time

  @minion @roster:stops @jobs:old_minion
  Scenario: A minion older than 5 minutes cannot run more commands
    * > ls
      | time is up: one Read is free, then stop and report what is done and what is left |

  @minion @roster:stops @jobs:old_minion
  Scenario: A minion older than 5 minutes can send a message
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
  Scenario: A minion past its time can still read one result
    * > Read(/tmp/result.md)
      | allowed |

  @minion @roster:stops @jobs:old_minion_read
  Scenario: A minion past its time cannot read a second result
    * > Read(/tmp/result.md)
      | time is up: one Read is free, then stop and report what is done and what is left |
