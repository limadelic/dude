@roster:looped
Feature: Dude loops

  Scenario: The loops list the looped dudes
    * > dude loops
      | dune.sage | sweep the dunes |
      | reef.kelp | check the tide |

  Scenario: A dom lists its own loops
    * > dude dom reef loops
      | reef.kelp | check the tide |
