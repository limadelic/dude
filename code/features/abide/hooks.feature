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
      * > jq -r '.hooks | to_entries[] | .key, .value[].hooks[].command' ~/.claude/settings.json
        | PreToolUse        |
        | bin/dude minion   |
        | PermissionRequest |
        | bin/dude minion   |
        | PreCompact        |
        | bin/dude recap    |
        | SessionStart      |
        | bin/dude recap    |
        | UserPromptSubmit  |
        | bin/dude recap    |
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
      * > jq -r '.hooks[][].hooks[].command | sub("/.*/"; "")' ~/.claude/settings.json
        """
        mine check
        mine save
        mine start
        """
      * > dude hooks on
        """
        hooks are on
        """
      * > jq -r '.hooks[][].hooks[].command | sub("/.*/"; "")' ~/.claude/settings.json
        """
        mine check
        dude minion
        mine save
        dude recap
        mine start
        dude recap
        dude recap
        dude minion
        dude recap
        """
      * > dude hooks off
        | hooks are off |
      * > jq -r '.hooks[][].hooks[].command | sub("/.*/"; "")' ~/.claude/settings.json
        """
        mine check
        mine save
        mine start
        """

  Rule: Hooks on leaves one recap of dude for each event

    @settings:promptpair
    Scenario: Hooks on and off keep the prompt hook of the user
      * > jq -r '.hooks.UserPromptSubmit[].hooks[].command|sub(".*code";"")' ~/.claude/settings.json
        """
        /usr/local/bin/mine prompt
        dude recap
        """
      * > dude hooks on
        | hooks are on |
      * > jq -r '.hooks.UserPromptSubmit[].hooks[].command|sub(".*code";"")' ~/.claude/settings.json
        """
        /usr/local/bin/mine prompt
        /bin/dude recap
        """
      * > dude hooks off
        | hooks are off |
      * > jq -r '.hooks.UserPromptSubmit[].hooks[].command|sub(".*code";"")' ~/.claude/settings.json
        """
        /usr/local/bin/mine prompt
        """

    @settings:recapmatch
    Scenario: Hooks on leaves one recap for a manual and an auto group
      * > jq -r '.hooks.PreCompact[].matcher' ~/.claude/settings.json
        """
        manual
        auto
        """
      * > jq -r '.hooks.PreCompact[].hooks[].command|sub(".*code";"")' ~/.claude/settings.json
        """
        dude recap
        dude recap
        """
      * > dude hooks on
        | hooks are on |
      * > jq -r '.hooks.PreCompact[].matcher' ~/.claude/settings.json
        """
        null
        """
      * > jq -r '.hooks.PreCompact[].hooks[].command|sub(".*code";"")' ~/.claude/settings.json
        """
        /bin/dude recap
        """
      * > jq -r .theme ~/.claude/settings.json
        """
        dark
        """

    @settings:recappair
    Scenario: Hooks on and off leave no old recap of dude
      * > jq -r '.hooks.PreCompact[].hooks[].command|sub(".*code";"")' ~/.claude/settings.json
        """
        dude recap
        /old/bin/dude recap
        """
      * > jq -r '.hooks.PreCompact[].hooks[]|"timeout \(.timeout)"' ~/.claude/settings.json
        """
        timeout 300
        timeout null
        """
      * > jq -r '.hooks.SessionStart[].matcher' ~/.claude/settings.json
        """
        startup|resume|compact
        compact
        """
      * > jq -r '.hooks.SessionStart[].hooks[].command|sub(".*code";"")' ~/.claude/settings.json
        """
        dude recap
        /old/bin/dude recap
        """
      * > dude hooks on
        | hooks are on |
      * > jq -r '.hooks.PreCompact[].hooks[].command|sub(".*code";"")' ~/.claude/settings.json
        """
        /bin/dude recap
        """
      * > jq -r '.hooks.PreCompact[].hooks[]|"timeout \(.timeout)"' ~/.claude/settings.json
        """
        timeout 300
        """
      * > jq -r '.hooks.SessionStart[].matcher' ~/.claude/settings.json
        """
        startup|resume|compact
        clear
        """
      * > jq -r '.hooks.SessionStart[].hooks[].command|sub(".*code";"")' ~/.claude/settings.json
        """
        /bin/dude recap
        /bin/dude recap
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
      * > jq -r '.hooks[][].hooks[].command | sub("/.*/"; "")' ~/.claude/settings.json
        """
        dude minion
        dude minion
        dude recap
        dude recap
        dude recap
        dude recap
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
