@roster:painted
Feature: Dude color paints dudes

  Scenario: One dude takes the color
    * > dude idol fig.finch color green
      """
      fig
        fig.finch
      """
    * > dude fig.finch color
      """
      fig
        fig.finch
      """

  Scenario: Each dude in a set takes the color
    * > dude idols *finch* color green
      """
      plum
        plum.finch
        plum.finch ⑂ tern
      fig
        fig.finch
        fig.finch ⑂ egret
      """
    * > dude idols *finch*
      """
      plum
        plum.finch
        plum.finch ⑂ tern
      fig
        fig.finch
        fig.finch ⑂ egret
      """

  Scenario: A set without forks leaves the forks
    * > dude idols -forks -*lark* color green
      """
      plum
        plum.finch
        plum.wren
      fig
        fig.finch
      """
    * > dude dom plum forks
      """
      plum
        plum.finch ⑂ tern
        ~plum.wren ⑂ moth
      """

  Scenario: Color default clears the color
    * > dude plum.finch color
      """
      plum
        plum.finch
      """
    * > dude idol plum.finch color default
      """
      plum
        plum.finch
      """
    * > dude plum.finch color
      """
      0 dudes
      """

  Scenario: A wrong color prints the usage
    * > dude ls color gren
      """
      Usage: dude FILTERS [COMMAND]
      """

  Scenario: A filter with no match paints nothing
    * > dude idols *gecko* color green
      """
      0 dudes
      """

  Scenario: A dude with no session is named
    * > dude dom fig idols color green
      """
      failed: no session: fig.lark
      fig
        fig.finch
        fig.finch ⑂ egret
        fig.lark
      """

  Scenario: A set shows the forks of the dudes it names
    * > dude idols plum.* color green
      """
      plum
        plum.finch
        plum.finch ⑂ tern
        plum.wren
      """
    * > dude idols plum.*
      """
      plum
        plum.finch
        plum.finch ⑂ tern
        plum.wren
      """

  Scenario: Color paints the dudes with no color
    * > dude ls -color color green
      """
      failed: no session: fig.lark
      fig
        fig.lark
      """
    * > dude ls
      """
      ash
        ash.heron
      plum
        plum.finch
        plum.finch ⑂ tern
        plum.wren
      fig
        fig.finch
        fig.finch ⑂ egret
        fig.lark
      """

  Scenario Outline: A set that is everybody is refused
    * > dude <words>
      """
      failed: that means more than one dude: name one
      """
    * > dude dom plum
      """
      plum
        plum.finch
        plum.finch ⑂ tern
        plum.wren
      """

    Examples:
      | words                     |
      | ls color green            |
      | * color green             |
      | -forks -color color green |
