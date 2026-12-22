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

  Scenario: Cat prints the whole local of the caller
    * I am lark ⑂ sprig
    * > dude me cat
    * the screen shows
      """
      # sprig

      ## Riley

      - keep the sprouts in the light

      ## Rules

      - keep the sprouts damp

      ## Plans

      - plant the beans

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

  Scenario: After a set cat is a message to the silo
    * > dude dom fig fork sprig cat
      | sent to lark ⑂ sprig |  |
      | exit 0 |  |
    * these silos got a message
      | lark ⑂ sprig | cat |

  Scenario: Without a session me fails
    * > dude me
      | failed: no session |  |
      | exit 1 |  |
