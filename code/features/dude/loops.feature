@roster:looped
Feature: Dude loops

  Scenario: The loops list the looped silos as numbered rows, not the silo without one
    * > dude loops
      | 1 | dune.sage |
      | 2 | reef.kelp |
      | (reef.tide) | |
    * > dude loops
      | exit 0 |

  Scenario: Silos loops shows the same numbered rows
    * > dude silos loops
      | 1 | dune.sage |
      | 2 | reef.kelp |
      | (🌊) | |
      | (reef.tide) | |
    * > dude silos loops
      | exit 0 |

  Scenario: A dom with loops numbers only the loops of that dom
    * > dude dom reef loops
      | 1 | reef.kelp |
      | (🌊) | |
      | (dune.sage) | |
    * > dude dom reef loops
      | exit 0 |
