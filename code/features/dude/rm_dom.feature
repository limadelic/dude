@roster:finches
Feature: Rm takes a dom out, and -rm brings it back

  Scenario: Rm shows the dom struck in the list
    * in the folder "zulu"
    * > dude new dom zulu 🦓
    * > dude dom zulu rm
      | removed: 🦓 zulu |
    * > dude doms
      | ~🦓 zulu |
      | plum |

  Scenario: -rm brings the dom back
    * in the folder "zulu"
    * > dude new dom zulu 🦓
    * > dude dom zulu rm
    * > dude dom zulu -rm
      | back: 🦓 zulu |
    * > dude doms
      | 🦓 zulu |
