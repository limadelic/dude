@roster:painted
Feature: A removed dom shows its forks struck, and -rm brings them back

  Scenario: A removed dom keeps its forks in the list
    * > dude dom plum rm
    * > dude forks
      """
      fig
        fig.finch ⑂ egret
      ~plum
        ~plum.finch ⑂ tern
        ~plum.wren ⑂ moth
      """
    * > dude dom plum -rm
    * > dude forks
      """
      plum
        plum.finch ⑂ tern
        ~plum.wren ⑂ moth
      fig
        fig.finch ⑂ egret
      """
