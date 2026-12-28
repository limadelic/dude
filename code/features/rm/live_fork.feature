@roster:retired
Feature: Rm of a dude with a live fork

  Scenario: The dude is struck and its live fork stays live
    * > dude heron rm
      | removed: heron |
    * > dude dom plum
      | ~heron |
      | heron ⑂ dew |
      | heron ⑂ mist |
