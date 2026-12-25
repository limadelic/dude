@roster:zulu
Feature: Dude dom

  Scenario: Dom lists its dudes
    * > dude dom zulu
      | zulu |
      | zulu.widget zulu.gear |
      | (yank) |
      | exit 0 |

  Scenario: Dom rows contain the marker and the text
    * > dude dom zulu
      | zulu | zulu.widget |
      |  | zulu.gear |
      | ZULU | ZULU.WIDGET |

  Scenario: Unknown dom fails
    * > dude dom nope
      | exit 1 |
