@roster:retired
Feature: Rm of a dude with a live fork

  Scenario: The dude is struck and its live fork stays live
    * > dude heron rm
      | removed: heron |
    * > dude dom plum
      | heron ⑂ dew |
      | heron ⑂ mist |

  Scenario: Rm of a live fork by its short name says it is on already
    * > dude dew -rm
      | heron ⑂ dew is on already |
