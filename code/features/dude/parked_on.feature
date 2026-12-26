@roster:switched
Feature: On brings back a parked dude

  @off:wick
  Scenario: On resumes a parked dude
    * > dude wick on
      | on: wick |

  @off:wick
  Scenario: A parked dude shows in its view
    * > dude wick
      | ok state: off |
      | bad local: none |
