@roster:looped
Feature: Dude loops

  Scenario: The loops list the looped dudes as numbered rows, not the dude without one
    * > dude loops
      | 1 | dune.sage |
      | 2 | reef.kelp |
      | (reef.tide) | |

  Scenario: Ls loops shows the same numbered rows
    * > dude ls loops
      | 1 | dune.sage |
      | 2 | reef.kelp |
      | (🌊) | |
      | (reef.tide) | |

  Scenario: A dom with loops numbers only the loops of that dom
    * > dude dom reef loops
      | 1 | reef.kelp |
      | (🌊) | |
      | (dune.sage) | |

  Scenario: A dude that cleared its session shows the loop it has now
    Given reef.kelp cleared its session and set the loop "stick to it"
    * > dude loops
      | 1 | dune.sage |
      | 2 | stick to it |
