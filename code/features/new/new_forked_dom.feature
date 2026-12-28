@roster:finches
Feature: New makes a forked dom

  Scenario: The forked dom hangs under its parent
    * > dude new dom plum ⑂ feat
      | made: plum ⑂ feat |
    * > dude doms
      """
      🎳 plum 3
      └─ feat 0
      🔴 fig  3
      """

  Scenario: A new dude in the forked dom is not in its parent
    * > dude new dom plum ⑂ feat
      """
      made: plum ⑂ feat
      """
    * > dude new solo robin dom plum ⑂ feat
      | made: robin |
    * > dude dom plum ⑂ feat
      """
      plum ⑂ feat
        robin
      """
    * > dude dom plum
      """
      🎳 plum
        ~plum
        ~plum.finch
        ~otter
      """

  Scenario: An unknown parent fails and makes nothing
    * > dude new dom gecko ⑂ feat
      | failed: unknown dom: gecko |
    * > dude doms
      """
      🎳 plum 3
      🔴 fig  3
      """
