@roster:roled
Feature: Todo
  Todo prints the todo of a dude, or of each dude of a set.
  Cards is the section of the local with the cards of the work, each with a number, like #12.

  Rule: A name and a section print only that section

    Scenario Outline: Todos of one dude print in the shell
      * > dude <words>
        | <name> |
        | <line> |
      Examples:
        | words      | name         | line                  |
        | lark todos | lark         | 1  sing the high notes |
        | todos lark | lark         | 1  sing the high notes |
        | todo @lark | lark         | 1  sing the high notes |
        | dash todos | fig.dash     | no todos              |
        | trill todo | lark ⑂ trill | 1  hum the scales      |

    Scenario Outline: A dude local prints only the section that the verb names
      * > dude lark <verb>
        | lark |
        | <line> |
      Examples:
        | verb  | line                          |
        | riley | - keep the choir in tune      |
        | todo  | 1  sing the high notes        |
        | rules | 1  sing it loud               |
        | plans | 1  book the hall              |
        | cards | 1  #12: bake the bread, walter |

    Scenario: The word cat before a section prints it
      * > dude lark cat todos
        | lark |
        | 1  sing the high notes |

  Rule: A set prints the name and the todo of each dude

    Scenario: Solos todo prints the name and the todo lines of each solo that has a todo
      * > dude solos todo
        | lark |
        | 1  sing the high notes |

    Scenario: A dom with no todo in any dude prints one line
      * > dude dom rec todos
        | no todos |

  Rule: A dude with no local prints no todos

    Scenario: A dude with no local prints no todos
      * > dude fig.dash todo
        | fig.dash |
        | no todos |

    @roster:walters
    Scenario: A live dude that is not in the list of dudes has no todos, in either word order
      * > dude walter mv sage
        | walter is walter1 now |
        | walter is sage now |
      * > dude todos sage
        | no todos |
      * > dude sage cat todos
        | no todos |

  Rule: Cards of an unknown dom are refused

    Scenario: Cards of an unknown dom say that the dom is unknown
      * > dude dom gecko cards
        """
        unknown dom: gecko
        """
