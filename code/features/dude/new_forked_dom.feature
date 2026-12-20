@roster:finches
Feature: New makes a forked dom

  Scenario: The forked dom stands after its parent, with the emoji of its parent
    * in the folder "zulu"
    * > dude new dom plum ⑂ feat
      | made: 🎳 plum ⑂ feat |
      | exit 0 |
    * > dude doms
      | exit 0 |
    * the rows come in this order
      | 🎳 plum        3 |
      | 🎳 plum ⑂ feat 0 |
      | 🔴 fig         3 |

  Scenario: A new silo in the forked dom is not in its parent
    * > dude new dom plum ⑂ feat
    * > dude new solo robin dom plum ⑂ feat
      | made: robin |
      | exit 0 |
    * > dude dom plum ⑂ feat
      | robin |
    * > dude dom plum
      | (robin) |

  Scenario: An unknown parent fails and makes nothing
    * > dude new dom gecko ⑂ feat
      | unknown dom: gecko |
      | exit 1 |
    * > dude doms
      | (gecko) |
