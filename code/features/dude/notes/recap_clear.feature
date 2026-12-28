Feature: Recap after a clear

  @roster:clearseat @hook:clear
  Scenario: After a clear the row takes the session of now
    * > dude recap
      """
      Your local: ~/fig/.claude/silos/lark/CLAUDE.local.md (missing, create it).
      """
    * > cat ~/.claude/dude/roster.json
      """
      {
        "silos": {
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
    * > cat ~/.claude/dude/roster.json
      """
      {
        "silos": {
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
    * > cat ~/.claude/dude/roster.json
      """
      {
        "silos": {
          "lark": { "id": "7d3e9a10-4000-4000-8000-000000000001", "emoji": "🪨", "dom": "fig", "type": "solo", "home": "~/fig/.claude/silos/lark" }
        },
        "doms": {
          "fig": { "label": "~/dom/fig  🔴", "path": "~/fig" }
        }
      }
      """
