@roster:stops
Feature: Hooks
  A hook is a script that Claude Code runs at an event, like a tool call.
  Hooks on puts the hooks of dude in the settings, and hooks off gives back the settings of before.

  Rule: Hooks on and then off gives back the settings as they were

    @settings:hooksonoff
    Scenario: Hooks on, then off, gives back the settings with no hooks of their own as they were
      * > jq . ~/.claude/settings.json
        """
        {
          "theme": "dark",
          "env": {
            "CLAUDE_X": "1"
          }
        }
        """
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

    @settings:userhooks
    Scenario: Hooks on, then off, gives back the settings with the hooks of the user as they were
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
      * > dude hooks on
        """
        hooks are on
        """
      * > dude hooks off
        | hooks are off |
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

  Rule: Hooks on leaves one recap of dude for each event

    @settings:promptpair
    Scenario: Hooks on and off keep the prompt hook of the user
      * > jq . ~/.claude/settings.json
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
                    "command": "dude recap"
                  }
                ]
              }
            ]
          }
        }
        """
      * > dude hooks on
        | hooks are on |
      * > jq '.hooks[][].hooks[].command |= sub("^/.*/dude "; "current ")' ~/.claude/settings.json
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
      * > dude hooks off
        | hooks are off |
      * > jq . ~/.claude/settings.json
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

    @settings:recapmatch
    Scenario: Hooks on leaves one recap for a manual and an auto group
      * > jq . ~/.claude/settings.json
        """
        {
          "hooks": {
            "PreCompact": [
              {
                "matcher": "manual",
                "hooks": [
                  {
                    "type": "command",
                    "command": "dude recap"
                  }
                ]
              },
              {
                "matcher": "auto",
                "hooks": [
                  {
                    "type": "command",
                    "command": "dude recap"
                  }
                ]
              }
            ]
          },
          "theme": "dark"
        }
        """
      * > dude hooks on
        | hooks are on |
      * > jq '.hooks[][].hooks[].command |= sub("^/.*/dude "; "current ")' ~/.claude/settings.json
        """
        {
          "hooks": {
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
          },
          "theme": "dark"
        }
        """

    @settings:recappair
    Scenario: Hooks on and off leave no old recap of dude
      * > jq . ~/.claude/settings.json
        """
        {
          "hooks": {
            "PreCompact": [
              {
                "matcher": "auto|manual",
                "hooks": [
                  {
                    "type": "command",
                    "command": "dude recap",
                    "timeout": 300
                  }
                ]
              },
              {
                "hooks": [
                  {
                    "type": "command",
                    "command": "/old/bin/dude recap"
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
                    "command": "dude recap"
                  }
                ]
              },
              {
                "matcher": "compact",
                "hooks": [
                  {
                    "type": "command",
                    "command": "/old/bin/dude recap"
                  }
                ]
              }
            ]
          }
        }
        """
      * > dude hooks on
        | hooks are on |
      * > jq '.hooks[][].hooks[].command |= sub("^/(?!old/).*/dude "; "current ")' ~/.claude/settings.json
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
      * > dude hooks off
        | hooks are off |
      * > jq . ~/.claude/settings.json
        """
        {}
        """

  Rule: Hooks on a second time says so and changes nothing

    Scenario: Hooks on two times says it the second time
      * > dude hooks on
        """
        hooks are on
        """
      * > dude hooks on
        | hooks are on already |

    @settings:hooksonoff
    Scenario: Hooks on two times puts each hook in only one time
      * > dude hooks on
        """
        hooks are on
        """
      * > dude hooks on
        | hooks are on already |
      * > jq -r '.hooks[][].hooks[].command | split(" ") | last' ~/.claude/settings.json
        """
        minion
        minion
        recap
        recap
        recap
        recap
        """

  Rule: Hooks off with no hooks says it is off already

    @settings:nohooks
    Scenario: Hooks off with no hooks changes nothing and says it is off already
      * > jq . ~/.claude/settings.json
        """
        {
          "theme": "dark"
        }
        """
      * > dude hooks off
        | hooks are off already |
      * > jq . ~/.claude/settings.json
        """
        {
          "theme": "dark"
        }
        """

  Rule: Settings that are not JSON change nothing

    @settings:notjson
    Scenario: Dude hooks on changes nothing when settings are not valid JSON
      * > cat ~/.claude/settings.json
        """
        { "theme": "dark",
        """
      * > dude hooks on
        | ~/.claude/settings.json is not valid JSON, repair it and type the command again |
      * > cat ~/.claude/settings.json
        """
        { "theme": "dark",
        """

  Rule: Any other word prints the usage

    Scenario: Any other word prints the usage
      * > dude hooks nope
        | Usage: dude hooks [on\|off] |
      * > ls -A ~/.claude
        """
        agents
        dude
        projects
        sessions
        """
