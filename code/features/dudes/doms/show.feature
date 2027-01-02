Feature: Doms show
  Dom with a name lists the dudes of that dom.

  Rule: A dom lists its dudes

    @roster:zulu
    Scenario: Dom lists its dudes
      * > dude dom zulu
        """
        zulu
          ~zulu.gear
          ~zulu.widget
        """

  Rule: A forked dom shows only its own dudes

    @roster:branched
    Scenario: A dom does not show the dudes of its forked dom
      * > dude dom fig
        """
        🔴 fig
          fig.finch
          fig.heron
          fig.heron ⑂ reed
        """

    @roster:branched
    Scenario: A forked dom shows only its own dudes, under its full name
      * > dude dom fig ⑂ feat
        """
        fig ⑂ feat
          robin
          fig.heron ⑂ feat
        """

  Rule: An unknown dom fails

    @roster:zulu
    Scenario: Unknown dom fails
      * > dude dom nope
        | unknown dom: nope |

    @roster:retired
    Scenario: A dom that is not in the list of dudes is unknown
      * > dude dom gecko
        | unknown dom: gecko |

    @roster:branched
    Scenario: An unknown forked dom fails with its full name
      * > dude dom fig ⑂ gecko
        | unknown dom: fig ⑂ gecko |
