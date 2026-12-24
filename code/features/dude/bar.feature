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
          "command": "$DUDE status_line",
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
          "command": "$DUDE status_line",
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
          "command": "$DUDE status_line",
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
          "command": "$DUDE status_line",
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

  Scenario: Any other words print the usage and exit 1
    * > dude bar sort
      | Usage: dude bar on\|off | |
      | exit 1 | |
    * these files are in the home
      | (.claude/settings.json) |

  Scenario: No words print the usage and exit 1
    * > dude bar
      | Usage: dude bar on\|off | |
      | exit 1 | |
    * these files are in the home
      | (.claude/settings.json) |
