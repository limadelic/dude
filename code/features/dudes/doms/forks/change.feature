@roster:painted
Feature: Change
  Off, on, color and mv work on a fork as on a dude.

  Rule: Off and on keep the session of a fork

    Scenario: Fork on brings a fork back with its session
      * > dude fork tern on
        | on: plum.finch ⑂ tern |

    @roster:forkdoms
    Scenario: Fork off stops the fork and keeps its session
      * > dude fork feat off
        | off: reed ⑂ feat |

  Rule: Color paints the fork

    Scenario: Fork color sets the color of the fork
      The fork tern of plum.finch has the job folder 5e7c0a10-0105-4000-8000-000000000105, the id of plum.finch ⑂ tern in the painted roster.
      * > dude fork tern color blue
        """
        plum
          plum.finch ⑂ tern
        """
      * > jq . ~/.claude/jobs/5e7c0a10-0105-4000-8000-000000000105/state.json
        """
        {
          "name": "plum.finch ⑂ tern",
          "sessionId": "5e7c0a10-0105-4000-8000-000000000105",
          "cwd": "/tmp/plum",
          "color": "blue"
        }
        """

  Rule: Mv gives a fork a new name or a new dom

    Scenario: Fork mv with a new name gives the fork that name
      * > dude fork tern mv swift
        | plum.finch ⑂ tern is swift now |
      * > dude ls
        """
        ash
          1  ash.heron
        plum
          2  plum.finch
          3  plum.wren
          4  swift
        fig
          5  fig.finch
          6  fig.finch ⑂ egret
          7  fig.lark
        """

    Scenario: Fork mv dom moves the fork to another dom
      * > dude fork tern mv dom fig
        | moved plum.finch ⑂ tern |
      * > dude dom fig
        """
        fig
          fig.finch
          fig.finch ⑂ egret
          fig.lark
          plum.finch ⑂ tern
        """
