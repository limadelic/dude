Feature: Clear
  Clear is the /clear of Claude Code: it starts a new session in the same window.
  Claude Code runs dude recap by a hook after it, so the dude goes on in the new session.

  Rule: After a clear the dude goes on in the new session

    @roster:clearseat
    Scenario: After a clear lark takes the new session, not the old
      The old session of lark is 7d3e9a10-4000-4000-8000-000000000001, the id of lark in the clearseat roster.
      The new session of lark is 7d3e9a10-4000-4000-8000-000000000002, the session_id of the clear hook, and the name of session 209 is lark.
      * > dude recap < ~/clear.json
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

    @roster:clearseat
    Scenario: A prompt after a clear takes the session of now
      * > dude recap < ~/prompt.json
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

  Rule: A fork of a removed dude gets the rules of its dude

    @roster:removedclear
    Scenario: After a clear, fork dude ⑂ feat of the removed dude gets the rules of dude
      * > dude rm dude
        | removed: dude |
      * > dude home_file ~/fig/.claude/dudes/dude/CLAUDE.md < ~/clearfork.json
        """
        You are dude.
        """
      * > cat ~/.claude/dude/forks/7f1a2b62-3000-4000-8000-000000003003/CLAUDE.md
        """
        You are dude.
        """

  Rule: A clear of an unknown session changes no dude

    @roster:clearseat
    Scenario: After a clear of an unknown session lark keeps the old one
      The old session of lark is 7d3e9a10-4000-4000-8000-000000000001, the id of lark in the clearseat roster.
      The unknown session is 7d3e9a10-4000-4000-8000-000000000003, the session_id of the ghost hook and the name of session 210; no dude has it.
      * > dude recap < ~/ghost.json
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
