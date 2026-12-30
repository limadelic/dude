@roster:painted
Feature: A removed dom shows its forks struck, and -rm brings them back

  Scenario: A removed dom keeps its forks in the list
    * > dude dom plum rm
      """
      removed: plum
      removed: plum.finch
      removed: plum.finch ⑂ tern
      removed: plum.wren
      """
    * > dude forks
      """
      fig
        fig.finch ⑂ egret
      ~plum
        ~plum.finch ⑂ tern
        ~plum.wren ⑂ moth
      """
    * > dude dom plum -rm
      """
      back: plum
      back: plum.finch
      back: plum.finch ⑂ tern
      back: plum.wren
      """
    * > dude forks
      """
      plum
        plum.finch ⑂ tern
        ~plum.wren ⑂ moth
      fig
        fig.finch ⑂ egret
      """

  Scenario: A fork with no dom of its own goes and comes back with its parent
    * > dude dom plum rm
      """
      removed: plum
      removed: plum.finch
      removed: plum.finch ⑂ tern
      removed: plum.wren
      """
    * > dude ls
      """
      ash
        1  ash.heron
      fig
        2  fig.finch
        3  fig.finch ⑂ egret
        4  fig.lark
      ~plum
        ~5  plum.finch
        ~6  plum.wren
      """
    * > dude dom plum -rm
      """
      back: plum
      back: plum.finch
      back: plum.finch ⑂ tern
      back: plum.wren
      """
    * > dude ls
      """
      ash
        1  ash.heron
      plum
        2  plum.finch
        3  plum.finch ⑂ tern
        4  plum.wren
      fig
        5  fig.finch
        6  fig.finch ⑂ egret
        7  fig.lark
      """

  @roster:forkdom
  Scenario: A fork with a dom of its own stays when the dom of its parent goes
    * > dude dom plum rm
      """
      removed: plum
      removed: plum.finch
      removed: plum.finch ⑂ tern
      removed: plum.wren
      """
    * > dude ls
      """
      ash
        1  ash.heron
        2  plum.finch ⑂ kite
      fig
        3  fig.finch
        4  fig.finch ⑂ egret
        5  fig.lark
      ~plum
        ~6  plum.finch
        ~7  plum.wren
      """
