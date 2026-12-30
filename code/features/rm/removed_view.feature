Feature: A dude of a removed dom is named with its dom

  @roster:painted
  Scenario: A dude of a removed dom says to bring back its dom
    * > dude dom plum rm
      """
      removed: plum
      removed: plum.finch
      removed: plum.finch ⑂ tern
      removed: plum.wren
      """
    * > dude plum.finch gig
      """
      plum.finch is removed, bring it back with: dude dom plum -rm
      """

  @roster:painted
  Scenario: On brings back a dude of a removed dom
    * > dude dom plum rm
      """
      removed: plum
      removed: plum.finch
      removed: plum.finch ⑂ tern
      removed: plum.wren
      """
    * > dude plum.finch on
      | back: plum.finch |
