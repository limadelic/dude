@roster:whoami
Feature: Me tells a silo who it is and prints its own section

  Scenario: Me shows who the caller is
    * I am lark ⑂ sprig
    * > dude me
      | lark ⑂ sprig |  |
      | dom: | fig |
      | parent: | lark |
      | local: | fig/.claude/silos/lark/CLAUDE.local.sprig.md |
    * > dude me
      | exit 0 |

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

  Scenario: A caller with no row is told to ask for one
    * I am moth
    * > dude me
      | No local for moth: ask silo to add your row. |  |
    * > dude me
      | exit 1 |

  Scenario: Without a session me fails
    * > dude me
      | failed: no session |  |
    * > dude me
      | exit 1 |
