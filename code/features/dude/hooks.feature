@roster:stops
Feature: Hooks on and off put the dude hooks in and out of the Claude Code settings

  Scenario: No settings file makes one with the three hooks
    * > dude hooks on
    * the screen shows
      """
      hooks are on
      """
    * the settings.json holds
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            }
          ],
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "compact",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        }
      }
      """

  Scenario: Hooks on two times change nothing the second time
    * > dude hooks on
    * the settings.json is remembered
    * > dude hooks on
    * the screen shows
      """
      hooks are on already
      """
    * the settings.json is unchanged

  Scenario: Hooks on then off gives back the same settings
    * the settings.json is
      """
      {
        "theme": "dark",
        "env": {
          "CLAUDE_X": "1"
        }
      }
      """
    * > dude hooks on
    * > dude hooks off
    * the screen shows
      """
      hooks are off
      """
    * the settings.json holds
      """
      {
        "theme": "dark",
        "env": {
          "CLAUDE_X": "1"
        }
      }
      """

  Scenario: Hooks off with no hooks changes nothing and says it is off already
    * the settings.json is
      """
      {
        "theme": "dark"
      }
      """
    * the settings.json is remembered
    * > dude hooks off
    * the screen shows
      """
      hooks are off already
      """
    * the settings.json is unchanged

  Scenario: The user hooks on each of the three events stay in their order
    * the settings.json is
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Read",
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine check"
                }
              ]
            }
          ],
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine save"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "startup",
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine start"
                }
              ]
            }
          ]
        },
        "theme": "dark"
      }
      """
    * the settings.json is remembered
    * > dude hooks on
    * the screen shows
      """
      hooks are on
      """
    * the settings.json holds
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Read",
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine check"
                }
              ]
            },
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            }
          ],
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine save"
                }
              ]
            },
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "startup",
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine start"
                }
              ]
            },
            {
              "matcher": "compact",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        },
        "theme": "dark"
      }
      """
    * > dude hooks off
    * the settings.json holds
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Read",
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine check"
                }
              ]
            }
          ],
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine save"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "startup",
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine start"
                }
              ]
            }
          ]
        },
        "theme": "dark"
      }
      """

  Scenario: Settings that are not valid JSON change nothing
    * the settings.json is
      """
      { "theme": "dark",
      """
    * the settings.json is remembered
    * > dude hooks on
      | settings.json is not valid JSON | |
    * the settings.json is unchanged

  Scenario: Any other word prints the usage
    * > dude hooks nope
      | Usage: dude hooks [on\|off] | |
    * these files are in the home
      | (.claude/settings.json) |

  Scenario: The dude named dude is denied Bash with the hooks on
    * the session "sid-hook-dude" is named "dude"
    * > dude hooks on
    * the hook "minion dude" runs with '{"session_id":"sid-hook-dude","tool_name":"Bash","tool_input":{}}'
    * the output includes '"permissionDecision":"deny"'

  Scenario: A subagent of the dude named dude is not denied with the hooks on
    * the session "sid-hook-dude" is named "dude"
    * > dude hooks on
    * the hook "minion dude" runs with '{"session_id":"sid-hook-dude","agent_id":"a1","tool_name":"Bash","tool_input":{}}'
    * the output is empty

  Scenario: A dude path that is gone is aimed at the current one
    * the settings.json is
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "/old/bin/dude minion dude"
                }
              ]
            }
          ]
        }
      }
      """
    * > dude hooks on
    * the screen shows
      """
      hooks are on
      """
    * the settings.json holds
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            }
          ],
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "compact",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        }
      }
      """

  Scenario: A name that is no dude before hooks says so
    * > dude dude hooks on
      | no dude named dude | |
    * these files are in the home
      | (.claude/settings.json) |
