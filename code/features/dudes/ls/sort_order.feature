@roster:sorting
Feature: Sort of a dom shows its order and its errors

  Scenario: The don comes first, then the others by name, capital letters first
    * > dude dom plum
      | heron       |
      | Crow        |
      | Wren        |
      | ant         |
      | finch       |
      | finch ⑂ dew |

  Scenario: Sort with an unknown dom fails
    * > dude dom gecko sort
      | unknown dom: gecko |

  Scenario: Sort with no set gives the usage
    * > dude sort
      | Usage: |

  @roster:figforks
  Scenario Outline: Sort says which dom it sorted
    * > dude <command>
      | sorted: fig |

    Examples:
      | command      |
      | dom fig sort |
      | sort dom fig |
