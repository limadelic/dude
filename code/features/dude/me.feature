@roster:whoami
Feature: Me tells a silo who it is and prints its own section

  Scenario: Me shows who the caller is
    * I am lark ⑂ sprig
    * > dude me
      | lark ⑂ sprig |  |
      | dom: | fig |
      | parent: | lark |
      | local: | fig/.claude/silos/lark/CLAUDE.local.sprig.md |
      | exit 0 |  |

  Scenario: A solo has no parent line
    * I am lark
    * > dude me
      | lark |  |
      | (parent:) |  |

  Scenario: Me with a section prints the caller's own section
    * I am lark ⑂ sprig
    * > dude me todo
    * the screen shows
      """
      lark ⑂ sprig

      - water the sprouts
      """

  Scenario: Whoami says the same as me
    * I am lark ⑂ sprig
    * > dude me whoami
      | lark ⑂ sprig |  |
      | dom: | fig |
      | parent: | lark |
      | local: | fig/.claude/silos/lark/CLAUDE.local.sprig.md |
      | exit 0 |  |

  Scenario: Cat prints the whole local of the caller
    * I am lark ⑂ sprig
    * > dude me cat
    * the screen shows
      """
      # sprig

      ## Rules

      - keep the sprouts damp

      ## Todo

      - water the sprouts
      """

  Scenario: A caller with no row is told to ask for one
    * I am moth
    * > dude me
      | No local for moth: ask silo to add your row. |  |
      | exit 1 |  |

  Scenario: A caller with no row gets the same line from cat
    * I am moth
    * > dude me cat
      | No local for moth: ask silo to add your row. |  |
      | exit 1 |  |

  Scenario: A caller with a row and no local file gets the ask from cat
    * I am lark
    * > dude me cat
      | No local for lark: ask silo to add your row. |  |
      | exit 1 |  |

  Scenario Outline: After a set <verb> is a message to the silo
    * > dude dom fig fork sprig <verb>
      | sent to lark ⑂ sprig |  |
      | exit 0 |  |
    * these silos got a message
      | lark ⑂ sprig | <verb> |

    Examples:
      | verb |
      | cat |
      | whoami |

  Scenario: Without a session me fails
    * > dude me
      | failed: no session |  |
      | exit 1 |  |
