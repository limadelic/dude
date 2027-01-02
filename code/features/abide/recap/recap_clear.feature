Feature: Recap after a clear

  @roster:clearseat @hook:clear
  Scenario: After a clear the row takes the session of now
    * > dude recap
      """
      Your local: ~/fig/.claude/silos/lark/CLAUDE.local.md (missing, create it).
      """
    * > jq . ~/.claude/dude/roster.json
      """
      {
        "dudes": {
          "lark": {
            "id": "7d3e9a10-4000-4000-8000-000000000002",
            "emoji": "🪨",
            "dom": "fig",
            "type": "solo",
            "home": "~/fig/.claude/silos/lark"
          }
        },
        "doms": {
          "fig": {
            "label": "~/dom/fig  🔴",
            "path": "~/fig"
          }
        }
      }
      """

  @roster:clearseat @hook:clearprompt
  Scenario: A prompt after a clear takes the session of now
    * > dude recap
      """
      Your local: ~/fig/.claude/silos/lark/CLAUDE.local.md (missing, create it).
      """
    * > jq . ~/.claude/dude/roster.json
      """
      {
        "dudes": {
          "lark": {
            "id": "7d3e9a10-4000-4000-8000-000000000002",
            "emoji": "🪨",
            "dom": "fig",
            "type": "solo",
            "home": "~/fig/.claude/silos/lark"
          }
        },
        "doms": {
          "fig": {
            "label": "~/dom/fig  🔴",
            "path": "~/fig"
          }
        }
      }
      """

  @roster:clearseat @hook:ghost
  Scenario: A session the roster does not know leaves the row as it is
    * > dude recap
      """
      Your local: ~/fig/CLAUDE.local.md.
      """
    * > jq . ~/.claude/dude/roster.json
      """
      {
        "silos": {
          "lark": {
            "id": "7d3e9a10-4000-4000-8000-000000000001",
            "emoji": "🪨",
            "dom": "fig",
            "type": "solo",
            "home": "~/fig/.claude/silos/lark"
          }
        },
        "doms": {
          "fig": {
            "label": "~/dom/fig  🔴",
            "path": "~/fig"
          }
        }
      }
      """

  @roster:removedclear @hook:clearfork
  Scenario: A clear of a fork of a removed dude gives the new session its rules
    * > dude rm dude
      | removed: dude |
    * > dude home_file ~/fig/.claude/dudes/dude/CLAUDE.md
      """
      You are dude.
      """
    * > cat ~/.claude/dude/forks/7f1a2b62-3000-4000-8000-000000003003/CLAUDE.md
      """
      You are dude.
      """
