@roster:whoami
Feature: A verb with no name acts on the caller's own silo

  Scenario: The todo with no name shows the caller's todo
    * I am lark ⑂ sprig
    * > dude todo
    * the screen shows
      """
      lark ⑂ sprig

      - water the sprouts
      """

  Scenario: The name line of a section is in the caller's color
    * I am lark ⑂ sprig
    * > dude todo
      | lark ⑂ sprig | green |
      | exit 0 |  |

  Scenario: A filtered section verb keeps the name line plain
    * I am lark ⑂ sprig
    * > dude silo lark ⑂ sprig todo
      | lark ⑂ sprig | default |
      | exit 0 |  |

  Scenario: A caller with no color gets a plain name line
    * I am lark ⑂ sprig
    * > dude color default
      | exit 0 |
    * > dude todo
      | lark ⑂ sprig | default |
      | exit 0 |  |

  Scenario Outline: A section verb with no name shows the caller's section
    * I am lark ⑂ sprig
    * > dude <verb>
    * the screen shows
      """
      lark ⑂ sprig

      <line>
      """
    Examples:
      | verb  | line                           |
      | riley | - keep the sprouts in the light |
      | rules | - keep the sprouts damp        |
      | plans | - plant the beans              |

  Scenario: Without a session a verb with no name fails
    * > dude todo
      | failed: no session |  |
      | exit 1 |  |

  Scenario: A caller with no row is told to ask for one
    * I am moth
    * > dude todo
      | No local for moth: ask silo to add your row. |  |
      | exit 1 |  |

