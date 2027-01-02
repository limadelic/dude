@roster:stops
Feature: Hooks off gives back the settings that were there before on

  @settings:hooksonoff
  Scenario: Hooks on then off gives back the same settings
    * > dude hooks on
      """
      hooks are on
      """
    * > dude hooks off
      | hooks are off |
    * > jq . ~/.claude/settings.json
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
    * > jq . ~/.claude/settings.json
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
    * > jq . ~/.claude/settings.json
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
