@roster:painted
Feature: Color is a filter

  Scenario: The colored dudes of a set are listed
    * > dude idols color
      """
      plum
        plum.finch
      fig
        fig.finch ⑂ egret
      """

  Scenario: The dudes with no color are listed
    * > dude idols -color
      """
      fig
        fig.finch
        fig.lark
      plum
        plum.finch ⑂ tern
        plum.wren
      """

  Scenario: The colored forks are listed
    * > dude ls color forks
      """
      fig
        fig.finch ⑂ egret
      """
