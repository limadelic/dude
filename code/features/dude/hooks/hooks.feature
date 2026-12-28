@roster:stops
Feature: Hooks on and off

  Scenario: Hooks on two times says it the second time
    * > dude hooks on
      """
      hooks are on
      """
    * > dude hooks on
      | hooks are on already |

  @settings:hooksonoff
  Scenario: Hooks on two times leaves the settings as one time does
    * > dude hooks on
      """
      hooks are on
      """
    * > dude hooks on
      | hooks are on already |
    * > grep -c command ~/.claude/settings.json
      """
      10
      """

  @settings:hooksonoff
  Scenario: Hooks on then off gives back the same settings
    * > dude hooks on
      """
      hooks are on
      """
    * > dude hooks off
      | hooks are off |
    * > cat ~/.claude/settings.json
      """
      {
        "theme": "dark",
        "env": {
          "CLAUDE_X": "1"
        }
      }
      """

  @settings:nohooks
  Scenario: Hooks off with no hooks changes nothing and says it is off already
    * > dude hooks off
      | hooks are off already |
    * > cat ~/.claude/settings.json
      """
      {
        "theme": "dark"
      }
      """

  @settings:userhooks
  Scenario: Hooks off gives back the user hooks
    * > dude hooks on
      """
      hooks are on
      """
    * > dude hooks off
      """
      hooks are off
      """
    * > cat ~/.claude/settings.json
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

  @settings:recapmatch
  Scenario: Hooks on leaves one bare recap beside a manual and an auto group
    * > dude hooks on
      | hooks are on |
    * > grep matcher ~/.claude/settings.json
      """
              "matcher": "compact",
              "matcher": "clear",
      """

  @settings:recappair
  Scenario: Hooks on leaves one recap for each event
    * > dude hooks on
      | hooks are on |
    * > cat ~/.claude/settings.json | sed "s|$(whence -p dude)|current|"
      """
      {
        "hooks": {
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "current recap",
                  "timeout": 300
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "startup|resume|compact",
              "hooks": [
                {
                  "type": "command",
                  "command": "current recap"
                }
              ]
            },
            {
              "matcher": "clear",
              "hooks": [
                {
                  "type": "command",
                  "command": "current recap"
                }
              ]
            }
          ],
          "PreToolUse": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "current minion"
                }
              ]
            }
          ],
          "UserPromptSubmit": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "current recap"
                }
              ]
            }
          ]
        }
      }
      """

  @settings:recappair
  Scenario: Hooks on then off leaves no line of ours
    * > dude hooks on
      """
      hooks are on
      """
    * > dude hooks off
      | hooks are off |
    * > cat ~/.claude/settings.json
      """
      {}
      """

  @settings:promptpair
  Scenario: Hooks on keeps one prompt recap of ours beside the user hook
    * > dude hooks on
      | hooks are on |
    * > cat ~/.claude/settings.json | sed "s|$(whence -p dude)|current|"
      """
      {
        "hooks": {
          "UserPromptSubmit": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine prompt"
                }
              ]
            },
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "current recap"
                }
              ]
            }
          ],
          "PreToolUse": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "current minion"
                }
              ]
            }
          ],
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "current recap"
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
                  "command": "current recap"
                }
              ]
            },
            {
              "matcher": "clear",
              "hooks": [
                {
                  "type": "command",
                  "command": "current recap"
                }
              ]
            }
          ]
        }
      }
      """

  @settings:promptpair
  Scenario: Hooks off leaves only the user hook of the prompt
    * > dude hooks on
      | hooks are on |
    * > dude hooks off
      | hooks are off |
    * > cat ~/.claude/settings.json
      """
      {
        "hooks": {
          "UserPromptSubmit": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine prompt"
                }
              ]
            }
          ]
        }
      }
      """

  @settings:notjson
  Scenario: Settings that are not valid JSON change nothing
    * > dude hooks on
      | failed: settings.json is not valid JSON |
    * > cat ~/.claude/settings.json
      """
      { "theme": "dark",
      """

  Scenario: Any other word prints the usage
    * > dude hooks nope
      | Usage: dude hooks [on\|off] |
    * > ls -A ~/.claude
      """
      dude
      projects
      sessions
      """

  Scenario: A name that is no dude before hooks says so
    * > dude walter hooks on
      | failed: no dude named walter |
    * > ls -A ~/.claude
      """
      dude
      projects
      sessions
      """
