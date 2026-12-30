@roster:alone
Feature: Rm crosses a session made by hand off the list

  Scenario: Rm crosses the session off the list
    * > dude rm dude
      | removed: dude |
    * > dude ls
      """
      no dudes yet, start with: dude yolo
      """

  @roster:faded
  Scenario: A dude that is off leaves the list
    * > dude plum.finch ⑂ tern rm
      """
      removed: plum.finch ⑂ tern
      """
    * > dude ls
      """
      ash
        1  ash.heron
      plum
        2  plum.finch
        3  plum.wren
      fig
        4  fig.finch
        5  fig.finch ⑂ egret
        6  fig.lark
      """
