@roster:forkprop
Feature: A fork is a row with a fork prop

  Scenario: A silo with a fork name in its row is a fork
    * > dude forks
      | otter ⑂ feat |
    * > dude fork feat
      | otter ⑂ feat |

  Scenario: A silo with the mark in its name only is not a fork
    * > dude forks
      | (reed ⑂ dew) |
    * > dude silos -forks
      | reed ⑂ dew |

  Scenario: A live session with no row is not a fork
    * > dude forks
      | otter ⑂ feat |
      | (finch ⑂ feat) |
    * > dude fork feat
      | otter ⑂ feat |
      | (finch ⑂ feat) |
