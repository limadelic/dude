@roster:whoami
Feature: Bar on and off put the status line in and out of the Claude Code settings

  Scenario: No settings file makes one with only the status line
    * > dude bar on
    * the screen shows
      """
      bar is on
      """
    * the exit is 0
    * the settings.json holds
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE bar",
          "padding": 0
        }
      }
      """

  Scenario: No status line is added at the end and the other keys stay in order
    * the settings.json is
      """
      {
        "theme": "dark",
        "env": {
          "CLAUDE_X": "1"
        }
      }
      """
    * > dude bar on
    * the screen shows
      """
      bar is on
      """
    * the exit is 0
    * the settings.json holds
      """
      {
        "theme": "dark",
        "env": {
          "CLAUDE_X": "1"
        },
        "statusLine": {
          "type": "command",
          "command": "$DUDE bar",
          "padding": 0
        }
      }
      """

  Scenario: Our status line at another path gets the new command and keeps its other keys
    * the settings.json is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "/old/bin/dude status_line",
          "padding": 2,
          "refreshInterval": 5
        },
        "theme": "dark"
      }
      """
    * > dude bar on
    * the screen shows
      """
      bar is on
      """
    * the exit is 0
    * the settings.json holds
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE bar",
          "padding": 2,
          "refreshInterval": 5
        },
        "theme": "dark"
      }
      """

  Scenario: Our status line at the same path changes nothing
    * the settings.json is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE bar",
          "padding": 0
        }
      }
      """
    * the settings.json is remembered
    * > dude bar on
    * the screen shows
      """
      bar is on already
      """
    * the exit is 0
    * the settings.json is unchanged

  Scenario: Another status line changes nothing and exits 1
    * the settings.json is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "/usr/local/bin/other status_line"
        }
      }
      """
    * the settings.json is remembered
    * > dude bar on
      | another status line is there | |
      | exit 1 | |
    * the settings.json is unchanged

  Scenario: Settings that are not valid JSON change nothing and exit 1
    * the settings.json is
      """
      { "theme": "dark",
      """
    * the settings.json is remembered
    * > dude bar on
      | settings.json is not valid JSON | |
      | exit 1 | |
    * the settings.json is unchanged

  Scenario: Settings that are not an object change nothing and exit 1
    * the settings.json is
      """
      [1, 2]
      """
    * the settings.json is remembered
    * > dude bar on
      | settings.json is not valid JSON | |
      | exit 1 | |
    * the settings.json is unchanged

  Scenario: Our status line is taken out and the other keys stay in order
    * the settings.json is
      """
      {
        "theme": "dark",
        "statusLine": {
          "type": "command",
          "command": "$DUDE status_line",
          "padding": 0
        },
        "env": {
          "CLAUDE_X": "1"
        }
      }
      """
    * > dude bar off
    * the screen shows
      """
      bar is off
      """
    * the exit is 0
    * the settings.json holds
      """
      {
        "theme": "dark",
        "env": {
          "CLAUDE_X": "1"
        }
      }
      """

  Scenario: Our status line at another path is taken out
    * the settings.json is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "/old/bin/dude status_line",
          "padding": 2
        }
      }
      """
    * > dude bar off
    * the screen shows
      """
      bar is off
      """
    * the exit is 0
    * the settings.json holds
      """
      {}
      """

  Scenario: No status line changes nothing and says it is off already
    * the settings.json is
      """
      {
        "theme": "dark"
      }
      """
    * the settings.json is remembered
    * > dude bar off
    * the screen shows
      """
      bar is off already
      """
    * the exit is 0
    * the settings.json is unchanged

  Scenario: No settings file makes none and says it is off already
    * > dude bar off
    * the screen shows
      """
      bar is off already
      """
    * the exit is 0
    * these files are in the home
      | (.claude/settings.json) |

  Scenario: Another status line changes nothing and exits 1 on off
    * the settings.json is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "/usr/local/bin/other status_line"
        }
      }
      """
    * the settings.json is remembered
    * > dude bar off
      | another status line is there | |
      | exit 1 | |
    * the settings.json is unchanged

  Scenario: Settings that are not valid JSON change nothing and exit 1 on off
    * the settings.json is
      """
      { "theme": "dark",
      """
    * the settings.json is remembered
    * > dude bar off
      | settings.json is not valid JSON | |
      | exit 1 | |
    * the settings.json is unchanged

  Scenario: Bar off takes the piece choices out so bar on gives the full bar
    * the settings.json is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE status_line",
          "padding": 0
        }
      }
      """
    * the bar file is
      """
      {
        "pieces": {
          "models": false
        },
        "order": [
          "usage",
          "context"
        ]
      }
      """
    * > dude bar off
    * the screen shows
      """
      bar is off
      """
    * the exit is 0
    * these files are in the home
      | (.claude/dude/bar.json) |
    * > dude bar on
    * > dude bar sort
    * the screen shows
      """
      bar on
      context on
      pomo off
      usage on
      models on
      account off
      """

  Scenario: No status line takes the bar file out and says it is off already
    * the settings.json is
      """
      {
        "theme": "dark"
      }
      """
    * the settings.json is remembered
    * the bar file is
      """
      {
        "pieces": {
          "models": false
        }
      }
      """
    * > dude bar off
    * the screen shows
      """
      bar is off already
      """
    * the exit is 0
    * these files are in the home
      | (.claude/dude/bar.json) |
    * the settings.json is unchanged

  Scenario: Another status line keeps the bar file and exits 1 on off
    * the settings.json is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "/usr/local/bin/other status_line"
        }
      }
      """
    * the bar file is
      """
      {
        "pieces": {
          "models": false
        }
      }
      """
    * the bar file is remembered
    * > dude bar off
      | another status line is there | |
      | exit 1 | |
    * the bar file is unchanged

  Scenario: Settings that are not valid JSON keep the bar file and exit 1 on off
    * the settings.json is
      """
      { "theme": "dark",
      """
    * the bar file is
      """
      {
        "pieces": {
          "models": false
        }
      }
      """
    * the bar file is remembered
    * > dude bar off
      | settings.json is not valid JSON | |
      | exit 1 | |
    * the bar file is unchanged

  Scenario: A broken bar file is taken out by bar off with our status line
    * the settings.json is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE bar",
          "padding": 0
        }
      }
      """
    * the bar file is
      """
      { "pieces":
      """
    * > dude bar off
    * the screen shows
      """
      bar is off
      """
    * the exit is 0
    * these files are in the home
      | (.claude/dude/bar.json) |

  Scenario: Bar on then bar off gives back the same settings
    * the settings.json is
      """
      {
        "theme": "dark",
        "env": {
          "CLAUDE_X": "1"
        }
      }
      """
    * > dude bar on
    * > dude bar off
    * the settings.json holds
      """
      {
        "theme": "dark",
        "env": {
          "CLAUDE_X": "1"
        }
      }
      """

  Scenario: A piece that is off is not in the status line and on again it is
    * > dude bar context off
    * the screen shows
      """
      context is off
      """
    * the exit is 0
    * the status line runs
    * the bar line has no "🧠"
    * > dude bar context on
    * the screen shows
      """
      context is on
      """
    * the status line runs
    * the bar line has "🧠"

  Scenario: A piece off writes the bar file and on again removes it
    * > dude bar models off
    * the screen shows
      """
      models is off
      """
    * the exit is 0
    * the bar file holds
      """
      {
        "pieces": {
          "models": false
        }
      }
      """
    * > dude bar models on
    * the screen shows
      """
      models is on
      """
    * the exit is 0
    * these files are in the home
      | (.claude/dude/bar.json) |

  Scenario: An unknown piece name changes nothing and exits 1
    * > dude bar nope on
      | no piece named nope | |
      | exit 1 | |
    * these files are in the home
      | (.claude/dude/bar.json) |

  Scenario: All pieces off make an empty status line
    * the bar file is
      """
      {
        "pieces": {
          "context": false,
          "pomo": false,
          "usage": false,
          "models": false,
          "account": false
        }
      }
      """
    * the status line runs
    * the bar line is empty
    * the exit is 0

  Scenario: A broken bar.json shows the default status line and a switch says so
    * the bar file is
      """
      { "pieces":
      """
    * the bar file is remembered
    * the status line runs
    * the bar line has "🧠"
    * the exit is 0
    * > dude bar context off
      | bar.json is not valid JSON | |
      | exit 1 | |
    * the bar file is unchanged

  Scenario: A piece that is off by default is on when the bar file says so, and off again removes it
    * > dude bar pomo on
    * the screen shows
      """
      pomo is on
      """
    * the exit is 0
    * the bar file holds
      """
      {
        "pieces": {
          "pomo": true
        }
      }
      """
    * > dude bar pomo off
    * the screen shows
      """
      pomo is off
      """
    * the exit is 0
    * these files are in the home
      | (.claude/dude/bar.json) |

  Scenario: Bare sort with our status line lists the bar on and the defaults
    * the settings.json is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE status_line",
          "padding": 0
        }
      }
      """
    * > dude bar sort
    * the screen shows
      """
      bar on
      context on
      pomo off
      usage on
      models on
      account off
      """
    * the exit is 0

  Scenario: Bare sort with no settings lists the bar off and the defaults
    * > dude bar sort
    * the screen shows
      """
      bar off
      context on
      pomo off
      usage on
      models on
      account off
      """
    * the exit is 0

  Scenario: Bare sort with another status line lists the bar off
    * the settings.json is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "/usr/local/bin/other status_line"
        }
      }
      """
    * > dude bar sort
    * the screen shows
      """
      bar off
      context on
      pomo off
      usage on
      models on
      account off
      """
    * the exit is 0

  Scenario: Sort puts the named pieces first and prints the bar
    * > dude bar sort models usage
    * the screen shows
      """
      bar off
      models on
      usage on
      context on
      pomo off
      account off
      """
    * the exit is 0
    * the bar file holds
      """
      {
        "order": [
          "models",
          "usage",
          "context",
          "pomo",
          "account"
        ]
      }
      """

  Scenario: Sort with no names puts the default order back and removes the file
    * the bar file is
      """
      {
        "order": [
          "models",
          "context"
        ]
      }
      """
    * > dude bar sort
    * the screen shows
      """
      bar off
      context on
      pomo off
      usage on
      models on
      account off
      """
    * the exit is 0
    * these files are in the home
      | (.claude/dude/bar.json) |

  Scenario: Sort keeps the pieces that are on or off
    * the bar file is
      """
      {
        "pieces": {
          "models": false
        }
      }
      """
    * > dude bar sort usage
    * the exit is 0
    * the bar file holds
      """
      {
        "pieces": {
          "models": false
        },
        "order": [
          "usage",
          "context",
          "pomo",
          "models",
          "account"
        ]
      }
      """

  Scenario: Sort with a name that is no piece changes nothing and exits 1
    * > dude bar sort nope
      | no piece named nope | |
      | exit 1 | |
    * these files are in the home
      | (.claude/dude/bar.json) |

  Scenario: Sort with a bar file that is not valid JSON changes nothing and exits 1
    * the bar file is
      """
      { "pieces":
      """
    * the bar file is remembered
    * > dude bar sort models
      | bar.json is not valid JSON | |
      | exit 1 | |
    * the bar file is unchanged

  Scenario: The stored order puts a missing name at the end
    * the bar file is
      """
      {
        "order": [
          "models",
          "nope",
          "models"
        ]
      }
      """
    * > dude bar sort models
    * the screen shows
      """
      bar off
      models on
      context on
      pomo off
      usage on
      account off
      """
    * the exit is 0

  Scenario: Any other words print the usage and exit 1
    * > dude bar nope
      | Usage: dude bar [on\|off\|PIECE\|PIECE on\|off\|sort [PIECE...]] | |
      | pieces: context pomo usage models account | |
      | exit 1 | |
    * these files are in the home
      | (.claude/settings.json) |

  Scenario: Bar on records the status line it wrote
    * > dude bar on
    * the screen shows
      """
      bar is on
      """
    * the exit is 0
    * the record holds
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE bar",
          "padding": 0
        }
      }
      """

  Scenario: Bar on over a record that is not valid JSON writes it new
    * the settings.json is
      """
      {
        "theme": "dark"
      }
      """
    * the record is
      """
      { "statusLine":
      """
    * > dude bar on
    * the screen shows
      """
      bar is on
      """
    * the record holds
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE bar",
          "padding": 0
        }
      }
      """

  Scenario: Bar on that aims our status line again records the new entry
    * the settings.json is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "/old/bin/dude status_line",
          "padding": 2,
          "refreshInterval": 5
        }
      }
      """
    * > dude bar on
    * the record holds
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE bar",
          "padding": 2,
          "refreshInterval": 5
        }
      }
      """

  Scenario: Bar on already leaves the record as it was
    * the settings.json is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE bar",
          "padding": 0
        }
      }
      """
    * the record is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE bar",
          "padding": 1
        }
      }
      """
    * the record is remembered
    * > dude bar on
    * the screen shows
      """
      bar is on already
      """
    * the exit is 0
    * the record is unchanged

  Scenario: Bar on with another status line leaves the record
    * the settings.json is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "/usr/local/bin/other status_line"
        }
      }
      """
    * the record is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE bar"
        }
      }
      """
    * the record is remembered
    * > dude bar on
      | another status line is there | |
      | exit 1 | |
    * the record is unchanged

  Scenario: Bar off takes the status line out of the record
    * the settings.json is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE bar",
          "padding": 0
        }
      }
      """
    * the record is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE bar",
          "padding": 0
        }
      }
      """
    * > dude bar off
    * the screen shows
      """
      bar is off
      """
    * the exit is 0
    * these files are in the home
      | (.claude/dude/settings.json) |

  Scenario: Bar off already takes the status line out of the record
    * the settings.json is
      """
      {
        "theme": "dark"
      }
      """
    * the record is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE bar",
          "padding": 0
        }
      }
      """
    * > dude bar off
    * the screen shows
      """
      bar is off already
      """
    * the exit is 0
    * these files are in the home
      | (.claude/dude/settings.json) |

  Scenario: Bar off with another status line keeps the record
    * the settings.json is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "/usr/local/bin/other status_line"
        }
      }
      """
    * the record is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE bar"
        }
      }
      """
    * the record is remembered
    * > dude bar off
      | another status line is there | |
      | exit 1 | |
    * the record is unchanged

  Scenario: Bar off with settings that are not valid JSON keeps the record
    * the settings.json is
      """
      { "theme": "dark",
      """
    * the record is
      """
      {
        "statusLine": {
          "type": "command",
          "command": "$DUDE bar"
        }
      }
      """
    * the record is remembered
    * > dude bar off
      | settings.json is not valid JSON | |
      | exit 1 | |
    * the record is unchanged
