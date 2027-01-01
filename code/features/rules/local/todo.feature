@roster:roled
Feature: Dude todo prints the todo lines of the dudes in a set

  Scenario: A fork named alone prints its name and its todo lines, not its rules
    * > dude dom fig fork sprig todo
      | wren ⑂ sprig |
      | 1  water the sprouts |
      | 2  call the yard |

  Scenario: A wide set prints the name and the todo lines of each solo with a todo
    * > dude solos todo
      | lark |
      | 1  sing the high notes |

  Scenario: A fork of a solo prints its own todo lines, not the todo of its solo
    * > dude solos forks todo
      | lark ⑂ trill |
      | 1  hum the scales |
      | wren ⑂ sprig |
      | 1  water the sprouts |
      | 2  call the yard |

  Scenario: A dude with no local prints no todos
    * > dude fig.dash todo
      | fig.dash |
      | no todos |

  Scenario: A dom with no todo in any dude prints one line
    * > dude dom rec todos
      | no todos |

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

  Scenario: A word after a fork that is no section verb is a message to the fork
    * > dude dom fig fork sprig notes
      | “notes” → sent to wren ⑂ sprig |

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

  @roster:walters
  Scenario: A live dude with no row: no todos by either word order
    * > dude walter mv sage
      | walter is walter1 now |
      | walter is sage now |
    * > dude todos sage
      | no todos |
    * > dude sage cat todos
      | no todos |

  @roster:katlive
  Scenario: A live dude that is the short name of a fork prints the fork's todo lines
    * > dude kat todo
      | sam ⑂ kat |
      | 1  sheet: write it |

  Scenario: The word cat before a section prints it
    * > dude lark cat todos
      | lark |
      | 1  sing the high notes |
