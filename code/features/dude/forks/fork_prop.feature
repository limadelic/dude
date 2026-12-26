@roster:forkprop
Feature: A fork is a row with a fork prop

  Scenario: A dude with a fork name in its row is a fork
    * > dude forks
      | fig |
      | otter ⑂ feat |
    * > dude fork feat
      | fig |
      | otter ⑂ feat |

  Scenario: A dude with the mark in its name only is not a fork
    * > dude forks
      | fig |
      | otter ⑂ feat |
    * > dude ls -forks
      | fig |
      | otter |
      | finch ⑂ feat |
      | reed |
      | reed ⑂ dew |
