@roster:onsort
Feature: On gives a parked dude its place in the sort

  @off:onsort
  Scenario: A parked dude brought back gets its order in its dom
    * > dude dom plum sort
      | sorted: plum |
    * > dude onsort on
      | on: onsort |
    * > cat ~/.claude/jobs/7f1a2b50/order
      """
      3
      """
