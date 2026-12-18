@roster:zulu
Feature: Dude dom

  Scenario: Dom lists its silos
    * > dude dom zulu
      | zulu |
      | zulu.widget zulu.gear |
      | (yank) |
      | exit 0 |

  Scenario: Unknown dom fails
    * > dude dom nope
      | exit 1 |
