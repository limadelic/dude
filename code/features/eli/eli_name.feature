@roster:elidude
Feature: A dude named eli acts like each other dude

  Scenario: The dude eli takes color purple
    * > dude eli color purple
      """
      fig
        eli
      """

  Scenario Outline: The dude eli takes <command>
    * > dude eli <command>
      """
      <out>
      """

    Examples:
      | command | out            |
      | mv zed  | eli is zed now |
      | rm      | removed: eli   |

  Scenario: The removed dude eli comes back
    * > dude eli rm
      """
      removed: eli
      """
    * > dude eli -rm
      """
      back: eli
      """
