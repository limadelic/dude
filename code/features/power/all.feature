@roster:allfilter
Feature: All takes every dude on the list, and no removed dude or fork

  Scenario: Rm of every dude takes none out
    * > dude all rm
      """
      rm takes one dude at a time: name one
      """

  Scenario: All off and all on take each dude, and no removed dude or fork
    * > dude all off
      """
      off: otter
      heron is busy, try again when the work is done
      off: wren
      """
    * > dude all on
      """
      on: otter
      heron is on already
      on: wren
      """

  @roster:painted
  Scenario: All color paints each dude on the list, no removed one and no fork
    * > dude fig.lark rm
      | removed: fig.lark |
    * > dude all color orange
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
        ~fig.lark
      """
    * > dude ls color
      """
      ash
        ash.heron
      plum
        plum.finch
        plum.wren
      fig
        fig.finch
        fig.finch ⑂ egret
      """
