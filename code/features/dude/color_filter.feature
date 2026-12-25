@roster:painted
Feature: Color is a filter

  Scenario: The colored dudes of a set are listed
    * > dude idols color
      | plum.finch | red |
      | fig.finch ⑂ egret | blue |
      | (plum.wren) | |
      | (ash.heron) | |
      | (fig.lark) | |

  Scenario: All colored dudes are listed
    * > dude ls color
      | plum.finch | red |
      | fig.finch ⑂ egret | blue |
      | (plum.wren) | |
      | (ash.heron) | |
      | (fig.lark) | |

  Scenario: The dudes with no color are listed
    * > dude idols -color
      | plum.wren | default |
      | fig.finch | default |
      | plum.finch ⑂ tern | default |
      | (ash.heron) | |
      | fig.lark | default |
      | (fig.finch ⑂ egret) | |

  Scenario: The dudes with no color are listed in any type
    * > dude ls -color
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
    * > dude ls color forks
      | fig.finch ⑂ egret | blue |
      | (plum.finch ⑂ tern) | |
      | (plum.wren) | |
