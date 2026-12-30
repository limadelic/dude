Feature: Bare ls numbers every row of the whole list

  @roster:finches
  Scenario: A bare ls numbers each dude across the doms
    * > dude ls
      | 🎳 plum       |
      | 1  plum       |
      | 2  plum.finch |
      | 3  otter      |
      | 🔴 fig        |
      | 4  fig        |
      | 5  fig.finch  |
      | 6  fig.heron  |

  @roster:finches
  Scenario: Ls with a name has no numbers
    * > dude ls otter
      | 🎳 plum |
      | otter   |
