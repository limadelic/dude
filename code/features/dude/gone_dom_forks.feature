@roster:painted
Feature: A removed dom takes its forks out of the lists, and -rm brings them back

  Scenario: The forks of a removed dom are in no list, and come back with the dom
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
