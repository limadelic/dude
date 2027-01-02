Feature: Sets

  Rule: All takes each dude, and no removed dude or fork

    @roster:allfilter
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

    @roster:allfilter @roster:painted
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

  Rule: Rm of all is refused, it takes one dude

    @roster:allfilter
    Scenario: Rm of every dude takes none out
      * > dude all rm
        """
        rm takes one dude at a time: name one
        """

  Rule: A name that two live sessions have is refused

    @roster:twins
    Scenario: Rm of a name that two live sessions have is refused
      * > dude rm dude
        | more than one dude named dude |

    @roster:twins
    Scenario: Off of a name that two live sessions have is refused
      * > dude off
        | more than one dude named dude |

    @roster:twins
    Scenario: Color of a name that two live sessions have is refused
      * > dude color green
        | more than one dude named dude |

  Rule: All with a filter beside it is refused

    @roster:figforks
    Scenario Outline: All with a filter beside it is refused, for <line>
      * > dude <line>
        """
        all stands alone, try: dude all COMMAND
        """

      Examples:
        | line       |
        | dom fig all off |
        | -all off   |
