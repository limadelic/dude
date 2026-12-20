@roster:pending
Feature: Rm with no number clears the whole set, the same as off

  Scenario: Rm clears all the nags of the set
    * > dude dom bay nags rm
      | exit 0 |
    * > dude nags
      | ash.wren |
      | (bay.reed) |

  Scenario: Rm clears all the loops of the set
    * > dude nags loops rm
      | exit 0 |
    * > dude loops
      | bay.sand |
      | (bay.reed) |
