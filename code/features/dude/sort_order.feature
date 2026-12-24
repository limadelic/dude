@roster:sorting
Feature: Sort saves the order of a dom for the agents screen

  Scenario: The don comes first, then the others by name, capital letters first
    * > dude dom plum
    * the rows come in this order
      | heron          |
      | Crow           |
      | Wren           |
      | ant            |
      | finch          |
      | finch ⑂ dew    |

  Scenario: Sort saves that order, and other doms keep theirs
    * > dude dom plum sort
      | exit 0 |
    * the agents screen has these numbers
      | 1 | heron       |
      | 2 | Crow        |
      | 3 | Wren        |
      | 4 | ant         |
      | 5 | finch       |
      | 6 | finch ⑂ dew |
      | 8 | fern        |
      | 6 | reed        |
    * no claude call was made

  Scenario: Sort with an unknown dom fails and saves nothing
    * > dude dom gecko sort
      | unknown dom: gecko |
      | exit 1 |
    * the agents screen has these numbers
      | 1 | ant         |
      | 2 | Wren        |
      | 3 | finch       |
      | 4 | Crow        |
      | 5 | heron       |
      | 6 | reed        |
      | 7 | finch ⑂ dew |
      | 8 | fern        |

  Scenario: Sort after a silo sorts its whole dom
    * > dude silo ant sort
      | exit 0 |
    * the agents screen has these numbers
      | 1 | heron       |
      | 2 | Crow        |
      | 3 | Wren        |
      | 4 | ant         |
      | 5 | finch       |
      | 6 | finch ⑂ dew |
      | 8 | fern        |
      | 6 | reed        |

  Scenario: Sort after a part of a dom sorts the whole dom
    * > dude dom plum forks sort
      | exit 0 |
    * the agents screen has these numbers
      | 1 | heron       |
      | 2 | Crow        |
      | 3 | Wren        |
      | 4 | ant         |
      | 5 | finch       |
      | 6 | finch ⑂ dew |
      | 8 | fern        |
      | 6 | reed        |

  Scenario: Sort after all silos sorts each dom
    * > dude silos sort
      | exit 0 |
    * the agents screen has these numbers
      | 1 | heron       |
      | 2 | Crow        |
      | 3 | Wren        |
      | 4 | ant         |
      | 5 | finch       |
      | 6 | finch ⑂ dew |
      | 1 | fern        |
      | 2 | reed        |

  Scenario: Sort with no set gives the usage and saves nothing
    * > dude sort
      | Usage: |
      | exit 1 |
    * the agents screen has these numbers
      | 1 | ant         |
      | 2 | Wren        |
      | 3 | finch       |
      | 4 | Crow        |
      | 5 | heron       |
      | 6 | reed        |
      | 7 | finch ⑂ dew |
      | 8 | fern        |
