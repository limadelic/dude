@roster:looped
Feature: Dude loops

  Scenario: The loops list the looped silos as numbered rows, not the silo without one
    * > dude loops
      | 1 | dune.sage |
      | 2 | reef.kelp |
      | (reef.tide) | |
    * > dude loops
      | exit 0 |

  Scenario: Silos loops shows the loops under their doms
    * > dude silos loops
      | 🏜 | dune |
      |    | dune.sage |
      | 🌊 | reef |
      |    | reef.kelp |
      | (reef.tide) | |
    * > dude silos loops
      | exit 0 |

  Scenario: A dom with loops keeps only that dom's loop
    * > dude dom reef loops
      | 🌊 | reef |
      |    | reef.kelp |
      | (dune.sage) | |
    * > dude dom reef loops
      | exit 0 |
