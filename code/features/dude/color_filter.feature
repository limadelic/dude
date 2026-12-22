@roster:painted
Feature: Color is a filter

  Scenario: The colored silos of a set are listed
    * > dude idols color
      | plum.finch | red |
      | fig.finch ⑂ egret | blue |
      | (plum.wren) | |
      | (ash.heron) | |
      | (fig.lark) | |
    * > dude idols color
      | exit 0 |

  Scenario: All colored silos are listed
    * > dude silos color
      | plum.finch | red |
      | fig.finch ⑂ egret | blue |
      | (plum.wren) | |
      | (ash.heron) | |
      | (fig.lark) | |
    * > dude silos color
      | exit 0 |

  Scenario: The silos with no color are listed
    * > dude idols -color
      | plum.wren | default |
      | fig.finch | default |
      | plum.finch ⑂ tern | default |
      | (ash.heron) | |
      | fig.lark | default |
      | (fig.finch ⑂ egret) | |
    * > dude idols -color
      | exit 0 |

  Scenario: The silos with no color are listed in any type
    * > dude silos -color
      | exit 0 |
    * the screen shows
      """
      ash
        ash.heron
      fig
        fig.finch
        fig.lark
      plum
        plum.finch ⑂ tern
        plum.wren
      """

  Scenario: The colored forks are listed
    * > dude silos color forks
      | fig.finch ⑂ egret | blue |
      | (plum.finch ⑂ tern) | |
      | (plum.wren) | |
    * > dude silos color forks
      | exit 0 |
