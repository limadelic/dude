@roster:painted
Feature: Color is a filter

  Scenario: The colored dudes of a set are listed
    * > dude idols color
      | plum.finch | red |
      | fig.finch ⑂ egret | blue |

  Scenario: The dudes with no color are listed
    * > dude idols -color
      | plum.wren | default |
      | fig.finch | default |
      | plum.finch ⑂ tern | default |
      | fig.lark | default |

  Scenario: The colored forks are listed
    * > dude ls color forks
      | fig.finch ⑂ egret | blue |
