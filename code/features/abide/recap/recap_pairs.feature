@roster:stops
Feature: Hooks on and off keep one recap line for each event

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
