@roster:grouped
Feature: Forks with the same suffix are a group

  Scenario: A suffix lists its forks from all doms, under their dom
    * > dude fork dew
      | 🌳 elm |
      | elm.fern ⑂ dew |
      | 🍂 oak |
      | oak.wren ⑂ dew |

  Scenario: The full name still gives one fork
    * > dude fork elm.fern ⑂ dew
      | 🌳 elm |
      | elm.fern ⑂ dew |

  Scenario: A dom and a suffix list only the forks of that dom
    * > dude dom oak fork dew
      | 🍂 oak |
      | oak.wren ⑂ dew |

  Scenario: An unknown suffix fails
    * > dude fork gecko
      | no fork named gecko |
