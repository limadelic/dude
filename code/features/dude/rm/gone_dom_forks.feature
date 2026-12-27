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
        ash.heron
      fig
        fig.finch
        fig.finch ⑂ egret
        fig.lark
      ~plum
        ~plum.finch
        ~plum.wren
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
        ash.heron
        plum.finch ⑂ kite
      fig
        fig.finch
        fig.finch ⑂ egret
        fig.lark
      ~plum
        ~plum.finch
        ~plum.wren
      """
