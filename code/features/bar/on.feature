Feature: Bar on
  The bar is the line of dude at the foot of Claude Code, below the prompt: its status line.
  Bar on puts it in the settings of Claude Code, and bar off takes it out.

  Rule: Bar on puts the dude bar in the status line

    @roster:whoami
    Scenario: Bar on with no settings file writes one with the dude bar
      * > dude bar on
        """
        bar is on
        """
      * > jq -r .statusLine.command ~/.claude/settings.json
        | dude bar |

    @roster:whoami @settings:theme_env
    Scenario: Bar on keeps the dark theme
      * > dude bar on
        | bar is on |
      * > jq .theme ~/.claude/settings.json
        """
        "dark"
        """
      * > jq -r .statusLine.command ~/.claude/settings.json
        | dude bar |

    @roster:whoami @settings:old_path_theme
    Scenario: Bar on replaces an old dude bar and keeps its refresh time
      * > jq -r .statusLine.command ~/.claude/settings.json
        """
        /old/bin/dude status_line
        """
      * > dude bar on
        | bar is on |
      * > jq -r .statusLine.command ~/.claude/settings.json
        | dude bar |
      * > jq .statusLine.refreshInterval ~/.claude/settings.json
        """
        5
        """

  Rule: A piece on puts the bar on

    @roster:barless
    Scenario: A piece on with the bar off shows in the bar at the next turn of the session
      * > dude bar
        | the bar is off, put it on with: dude bar on |
      * > dude bar brain on
        | bar is on   |
        | brain is on |
      * > jq -r .statusLine.command ~/.claude/settings.json
        | dude bar |
      * > dude bar < ~/status.json
        """
        🧠 █████░░░░ 🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░
        """

  Rule: Bar off takes the dude bar out

    @roster:whoami @settings:dude_status_line_keys
    Scenario: Bar off takes out its status line and keeps the other settings
      * > dude bar off
        | bar is off |
      * > jq . ~/.claude/settings.json
        """
        {
          "theme": "dark",
          "env": {
            "CLAUDE_X": "1"
          }
        }
        """

    @roster:whoami @settings:theme_env
    Scenario: Bar on and off gives the same settings back
      * > jq . ~/.claude/settings.json
        """
        {
          "theme": "dark",
          "env": {
            "CLAUDE_X": "1"
          }
        }
        """
      * > dude bar on
        | bar is on |
      * > dude bar off
        | bar is off |
      * > jq . ~/.claude/settings.json
        """
        {
          "theme": "dark",
          "env": {
            "CLAUDE_X": "1"
          }
        }
        """

  Rule: Bar off forgets the pieces that were off

    @roster:barmodels
    Scenario: Bar on after bar off shows the models again
      * > dude bar on
        """
        bar is on
        """
      * > dude bar models off
        """
        models is off
        """
      * > dude bar off
        """
        bar is off
        """
      * > dude bar on
        """
        bar is on
        """
      * > dude bar
        """
        🧠 █████░░░░ 🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░ 🎭⁶🐸⁴
        """

  Rule: On or off twice says so

    @roster:whoami @settings:our_bar
    Scenario: Bar on twice says it is on already
      * > dude bar on
        | bar is on already |

    @roster:whoami @settings:theme_only
    Scenario: Bar off with no dude bar
      * > dude bar off
        | bar is off already |

  Rule: The status line of another tool stays, and broken settings stay

    @roster:whoami @settings:other_bar
    Scenario: Bar on leaves the status line of another tool as it is
      * > dude bar on
        | another status line is in ~/.claude/settings.json, take it out and type: dude bar on |
      * > jq . ~/.claude/settings.json
        | "command": "/usr/local/bin/other status_line" |

    @roster:whoami @settings:other_bar
    Scenario: Bar off leaves the status line of another tool as it is
      * > dude bar off
        | another status line is there |
      * > jq . ~/.claude/settings.json
        | "command": "/usr/local/bin/other status_line" |

    @roster:whoami @settings:broken_theme
    Scenario: Broken settings stay as they are
      * > dude bar on
        | ~/.claude/settings.json is not valid JSON, repair it and type the command again |
      * > cat ~/.claude/settings.json
        | { "theme": "dark", |

  Rule: Bar on and bar off take no name

    @roster:barnamed
    Scenario Outline: Bar on or off with a name is refused
      * > dude lark <words>
        """
        <out> takes no name
        """

      Examples:
        | words         | out           |
        | bar off       | bar off       |
        | bar on        | bar on        |

    @roster:barnamed
    Scenario: A refused name bar off leaves the bar as it was
      * > dude lark bar off
        """
        bar off takes no name
        """
      * > dude lark bar
        """
        🧠 █████▓▓▓░ 🌞 ████░░░░░ 🌛 ██░░░░░░░ 🎭⁶🐸⁴
        """
