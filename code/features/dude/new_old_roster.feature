@roster:oldroster
Feature: New writes into the old roster file when only that one is there

  Scenario: A new dude goes into the old roster file
    * > cd ~/fig
    * > dude new robin
      | made: robin |
    * > cat ~/dude/silos/silo/.claude/skills/silo/silos.json
      """
      {
        "silos": {
          "wren": {
            "id": "7f1a2b3c-0601-4000-8000-000000000601",
            "emoji": "🐦",
            "type": "solo",
            "home": "~/loon/.claude/silos/wren"
          },
          "robin": {
            "id": "1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d",
            "type": "solo",
            "home": "~/fig/.claude/dudes/robin"
          }
        },
        "doms": {
          "elm": {
            "label": "~/elm",
            "path": "~/elm"
          }
        }
      }
      """
    * > ls -A ~/.claude
      """
      jobs
      launches
      projects
      """
