@roster:grouped
Feature: Forks with the same suffix are a group

  Scenario: A suffix lists its forks from all doms, under their dom
    * > dude fork dew
      | 🌳 elm |
      | elm.fern ⑂ dew |
      | 🍂 oak |
      | oak.wren ⑂ dew |
      | (oak.wren ⑂ mist) |
      | exit 0 |

  Scenario: The full name still gives one fork
    * > dude fork elm.fern ⑂ dew
      | elm.fern ⑂ dew |
      | (oak.wren) |
      | exit 0 |

  Scenario: A dom and a suffix list only the forks of that dom
    * > dude dom oak fork dew
      | oak.wren ⑂ dew |
      | (oak.wren ⑂ mist) |
      | (elm.fern) |
      | exit 0 |

  Scenario: An unknown suffix fails and says so
    * > dude fork gecko
      | no fork named gecko |
      | exit 1 |
