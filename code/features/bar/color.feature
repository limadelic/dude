Feature: Color
  Color sets the color that Claude Code gives the caller, or each dude of a set; it is not a color of the bar.
  A set is a word that names many dudes, like a dom or all.

  Rule: Color sets and prints the color of the caller

    @roster:whoami @dude:sprig
    Scenario: Color with a name sets the caller's color
      * > dude color red
      * > dude color
        | red |

    @roster:whoami @dude:sprig
    Scenario: Color with no name prints the caller's color
      * > dude color
        | green |

    @roster:whoami @dude:dusk
    Scenario: A caller with no color key prints default
      * > dude color
        | default |

    @roster:whoami @dude:sprig
    Scenario: Color default clears the caller's color
      * > dude color default
      * > dude color
        | default |
      * > dude ls color forks
        | 0 dudes |

  Rule: In a plain shell, color acts on the dude named dude

    @roster:duded
    Scenario: Color shows the color of dude
      * > dude ls
        """
        elm
          1  dude
          2  swift
          3  wren
        """
      * > dude color
        | default |

    @roster:duded
    Scenario: A color paints dude
      * > dude color orange
        | elm  |
        | dude |
      * > dude color
        | orange |

    @roster:byname
    Scenario Outline: Color with no dude named dude says so
      * > dude <sentence>
        | no dude named dude |

      Examples:
        | sentence     |
        | color        |
        | color orange |

  Rule: Color paints each dude of a set

    @roster:painted
    Scenario: Color on one dude keeps it under its dom
      * > dude idol fig.finch color green
        """
        fig
          fig.finch
        """
      * > dude fig.finch color
        """
        fig
          fig.finch
        """

    @roster:painted
    Scenario: Color on a set keeps each dude under its dom
      * > dude idols *finch* color green
        """
        plum
          plum.finch
          plum.finch ⑂ tern
        fig
          fig.finch
          fig.finch ⑂ egret
        """
      * > dude idols *finch*
        """
        plum
          plum.finch
          plum.finch ⑂ tern
        fig
          fig.finch
          fig.finch ⑂ egret
        """

    @roster:painted
    Scenario: A set without forks leaves the forks
      * > dude idols -forks -*lark* color green
        """
        plum
          plum.finch
          plum.wren
        fig
          fig.finch
        """
      * > dude dom plum forks
        """
        plum
          plum.finch ⑂ tern
          ~plum.wren ⑂ moth
        """

    @roster:painted
    Scenario: A set shows the forks of the dudes it names
      * > dude idols plum.* color green
        """
        plum
          plum.finch
          plum.finch ⑂ tern
          plum.wren
        """
      * > dude idols plum.*
        """
        plum
          plum.finch
          plum.finch ⑂ tern
          plum.wren
        """

    @roster:painted
    Scenario: Color default clears the color
      * > dude plum.finch color
        """
        plum
          plum.finch
        """
      * > dude idol plum.finch color default
        """
        plum
          plum.finch
        """
      * > dude plum.finch color
        """
        0 dudes
        """

  Rule: The word color picks the dudes that have a color

    @roster:painted
    Scenario: The colored dudes of a set are listed
      * > dude idols color
        """
        plum
          plum.finch
        fig
          fig.finch ⑂ egret
        """

    @roster:painted
    Scenario: The dudes with no color are listed
      * > dude idols -color
        """
        fig
          fig.finch
          fig.lark
        plum
          plum.finch ⑂ tern
          plum.wren
        """

    @roster:painted
    Scenario: The colored forks are listed
      * > dude ls color forks
        """
        fig
          fig.finch ⑂ egret
        """

  Rule: Color names each dude that has no session

    @roster:painted
    Scenario: Color names each dude that has no session
      * > dude dom fig idols color green
        """
        fig.lark has no session
        fig
          fig.finch
          fig.finch ⑂ egret
          fig.lark
        """

    @roster:painted
    Scenario: Color names the dude with no session
      * > dude ls -color color green
        """
        fig.lark has no session
        fig
          fig.lark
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

  Rule: The old sessions of a dude stay as they are

    @roster:paintold
    Scenario: Color on one dude leaves its old job files unchanged
      The stopped plum.old job is the file 0ld0ld00, the working plum.old job is the file 0ld0ld01.
      The row of dude dom plum proves the old plum.old jobs stay listed beside plum.wren.
      * > jq . ~/.claude/jobs/0ld0ld00/state.json
        """
        {
          "name": "plum.old",
          "sessionId": "5e7c0a10-0104-4000-8000-000000000104",
          "cwd": "/tmp/plum",
          "state": "stopped",
          "createdAt": "2030-01-01T00:00:00.000Z"
        }
        """
      * > jq . ~/.claude/jobs/0ld0ld01/state.json
        """
        {
          "name": "plum.old",
          "sessionId": "5e7c0a10-0104-4000-8000-000000000104",
          "cwd": "/tmp/plum",
          "state": "working",
          "createdAt": "2030-01-01T00:00:00.000Z"
        }
        """
      * > dude idol plum.wren color blue
        """
        plum
          ~plum.wren
        """
      * > jq . ~/.claude/jobs/5e7c0a10-0104-4000-8000-000000000104/state.json
        """
        {
          "name": "plum.wren",
          "sessionId": "5e7c0a10-0104-4000-8000-000000000104",
          "cwd": "/tmp/plum",
          "createdAt": "2030-01-02T00:00:00.000Z",
          "color": "blue"
        }
        """
      * > jq . ~/.claude/jobs/0ld0ld00/state.json
        """
        {
          "name": "plum.old",
          "sessionId": "5e7c0a10-0104-4000-8000-000000000104",
          "cwd": "/tmp/plum",
          "state": "stopped",
          "createdAt": "2030-01-01T00:00:00.000Z"
        }
        """
      * > jq . ~/.claude/jobs/0ld0ld01/state.json
        """
        {
          "name": "plum.old",
          "sessionId": "5e7c0a10-0104-4000-8000-000000000104",
          "cwd": "/tmp/plum",
          "state": "working",
          "createdAt": "2030-01-01T00:00:00.000Z"
        }
        """
      * > dude dom plum
        | plum.old |

  Rule: Color refuses a wrong color, no match or everybody

    @roster:painted
    Scenario: A wrong color prints the usage
      * > dude ls color gren
        """
        Usage: dude FILTERS [COMMAND]
        """

    @roster:painted
    Scenario: A filter with no match paints nothing
      * > dude idols *gecko* color green
        """
        0 dudes
        """

    @roster:painted
    Scenario Outline: A set that names every dude is refused
      * > dude <words>
        """
        that means more than one dude: name one
        """
      * > dude dom plum
        """
        plum
          plum.finch
          plum.finch ⑂ tern
          plum.wren
        """

      Examples:
        | words                     |
        | ls color green            |
        | * color green             |
        | -forks -color color green |
