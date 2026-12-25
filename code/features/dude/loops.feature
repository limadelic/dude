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
    * > dude ls loops
      | 1 | dune.sage |
      | 2 | reef.kelp |
      | (🌊) | |
      | (reef.tide) | |
    * > dude ls loops
      | exit 0 |

  Scenario: A dom with loops numbers only the loops of that dom
    * > dude dom reef loops
      | 1 | reef.kelp |
      | (🌊) | |
      | (dune.sage) | |
    * > dude dom reef loops
      | exit 0 |

  Scenario: A dude that cleared its session shows the loop it has now
    Given reef.kelp cleared its session and set the loop "stick to it"
    * > dude loops
      | 1 | dune.sage |
      | 2 | stick to it |
