Feature: Dom

  Rule: Rm strikes a dom in the list, and -rm brings it back

    @roster:finches
    Scenario: Rm shows the dom struck in the list
      * > cd ~/zulu
      * > dude new dom zulu 🦓
        | made: 🦓 zulu |
      * > dude dom zulu rm
        | removed: 🦓 zulu |
      * > dude doms
        | ~🦓 zulu |
        | plum |

    @roster:finches
    Scenario: -rm brings the dom back
      * > cd ~/zulu
      * > dude new dom zulu 🦓
        | made: 🦓 zulu |
      * > dude dom zulu rm
        | removed: 🦓 zulu |
      * > dude dom zulu -rm
        | back: 🦓 zulu |
      * > dude doms
        | 🦓 zulu |

    @roster:retired
    Scenario: Rm after a dom shows the dudes of that dom struck
      * > dude dom elm rm
        | removed: elm.fern |
      * > dude ls
        | 3  heron     |

    @roster:retired
    Scenario: Rm after a dom shows the dom struck in every list
      * > dude dom elm rm
        | removed: 🌳 elm    |
        | removed: elm      |
        | removed: elm.fern |
      * > dude ls
        | 3  heron     |
      * > dude doms
        """
        🎳 plum 6
        ~🌳 elm  0
        """
      * > dude dom elm
        | unknown dom: elm |

    @roster:retired
    Scenario: -rm on the dom brings its dudes back on
      * > dude dom elm rm
        | removed: 🌳 elm    |
        | removed: elm      |
        | removed: elm.fern |
      * > dude dom elm -rm
        | back: 🌳 elm |
      * > dude ls
        """
        🎳 plum
          1  plum
          2  gull
          3  heron
          4  heron ⑂ dew
          5  heron ⑂ mist
          6  otter
        🌳 elm
          7  elm
          8  elm.fern
        """

  Rule: A removed dom keeps its forks, struck

    @roster:painted @roster:faded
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
        fig
          fig.finch ⑂ egret
        plum
          plum.finch ⑂ tern
          ~plum.wren ⑂ moth
        """

  Rule: A fork goes and comes back with the dom of its parent

    @roster:painted @roster:faded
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
        fig
          2  fig.finch
          3  fig.finch ⑂ egret
          4  fig.lark
        plum
          5  plum.finch
          6  plum.finch ⑂ tern
          7  plum.wren
        """
      * > dude forks
        """
        fig
          fig.finch ⑂ egret
        plum
          plum.finch ⑂ tern
          ~plum.wren ⑂ moth
        """

  Rule: A fork with a dom of its own stays

    @roster:painted @roster:forkdom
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
        """

  Rule: On brings back a dude of a removed dom

    @roster:painted
    Scenario: On brings back a dude of a removed dom
      * > dude dom plum rm
        """
        removed: plum
        removed: plum.finch
        removed: plum.finch ⑂ tern
        removed: plum.wren
        """
      * > dude plum.finch on
        | back: plum.finch |

  Rule: A dude of a removed dom says to bring back its dom

    @roster:painted
    Scenario: A dude of a removed dom says to bring back its dom
      * > dude dom plum rm
        """
        removed: plum
        removed: plum.finch
        removed: plum.finch ⑂ tern
        removed: plum.wren
        """
      * > dude plum.finch gig
        """
        plum.finch is removed, bring it back with: dude dom plum -rm
        """
