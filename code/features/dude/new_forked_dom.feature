@roster:finches
Feature: New makes a forked dom

  Scenario: The forked dom hangs under its parent
    * in the folder "zulu"
    * > dude new dom plum ⑂ feat
      | made: plum ⑂ feat |
    * > dude doms
    * the screen shows
      """
      🎳 plum 3
      └─ feat 0
      🔴 fig  3
      """

  Scenario: A new dude in the forked dom is not in its parent
    * > dude new dom plum ⑂ feat
    * > dude new solo robin dom plum ⑂ feat
      | made: robin |
    * > dude dom plum ⑂ feat
      | robin |
    * > dude dom plum
      | (robin) |

  Scenario: An unknown parent fails and makes nothing
    * > dude new dom gecko ⑂ feat
      | unknown dom: gecko |
    * > dude doms
      | (gecko) |
