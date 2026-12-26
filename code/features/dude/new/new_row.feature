@roster:freenewbare
Feature: New writes the row of the dude in the roster

  Scenario: A dude with no dom gets a solo row with its home
    * > cd ~/fig
    * > dude new robin
      | made: robin |
    * > cat ~/.claude/dude/roster.json
      """
      {
        "doms": {},
        "silos": {
          "robin": {
            "id": "1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d",
            "type": "solo",
            "home": "~/fig/.claude/dudes/robin"
          }
        }
      }
      """
