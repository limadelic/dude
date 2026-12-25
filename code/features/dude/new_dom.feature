@roster:finches
Feature: New makes a dom

  Scenario: New makes a dom and shows it
    * > dude new dom zulu 🦓
      | made: 🦓 zulu |
    * > dude doms
      """
      🎳 plum 3
      🔴 fig  3
      🦓 zulu 0
      """

  Scenario: A dom that is there fails and does not change
    * > dude new dom plum 🦓
      | failed: plum is there already |
    * > dude doms
      """
      🎳 plum 3
      🔴 fig  3
      """

  Scenario: A new dude can go in the new dom at once
    * > dude new dom zulu 🦓
    * > dude new solo robin dom zulu
      | made: robin |
    * > dude dom zulu solos
      | robin |

  Scenario: New makes the dom when the dude folder is not there
    * the dude folder is not there
    * > dude new dom zulu 🦓
      | made: 🦓 zulu |
    * > dude doms
      """
      🎳 plum 3
      🔴 fig  3
      🦓 zulu 0
      """
