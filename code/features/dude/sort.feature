@roster:linked
Feature: Sort numbers the sessions of one dom for the agents screen

  Scenario: Sort in a forked dom leaves the sessions of its parent as they are
    * > dude dom fig ⑂ feat sort
      | exit 0 |
    * the agents screen has these numbers
      | 1 | ant |
      | 2 | fig.heron ⑂ feat |
      | 3 | robin |
      | 7 | fig.wren |
      | 8 | fig.heron |
      | 9 | fig.finch |

  Scenario: Sort in a dom leaves the sessions of its forked dom as they are
    * > dude dom fig sort
      | exit 0 |
    * the agents screen has these numbers
      | 1 | fig.finch |
      | 2 | fig.heron |
      | 3 | fig.wren |
      | 1 | robin |
      | 2 | ant |
      | 3 | fig.heron ⑂ feat |
