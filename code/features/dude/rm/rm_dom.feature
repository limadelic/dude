@roster:finches
Feature: Rm takes a dom out, and -rm brings it back

  Scenario: Rm shows the dom struck in the list
    * > cd ~/zulu
    * > dude new dom zulu 🦓
      | made: 🦓 zulu |
    * > dude dom zulu rm
      | removed: 🦓 zulu |
    * > dude doms
      | ~🦓 zulu |
      | plum |

  Scenario: -rm brings the dom back
    * > cd ~/zulu
    * > dude new dom zulu 🦓
      | made: 🦓 zulu |
    * > dude dom zulu rm
      | removed: 🦓 zulu |
    * > dude dom zulu -rm
      | back: 🦓 zulu |
    * > dude doms
      | 🦓 zulu |
