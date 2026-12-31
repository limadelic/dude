@roster:stops
Feature: Hooks keep a user prompt hook beside our prompt recap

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
          "PermissionRequest": [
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
