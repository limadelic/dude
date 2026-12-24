Feature: Silos

  @roster:finches
  Scenario: A glob keeps the finch silos under their doms
    * > dude silos *finch
      | 🎳          | plum       |
      |             | plum.finch |
      | 🔴          | fig        |
      |             | fig.finch  |
      | (fig.heron) |            |
      | (otter)     |            |
