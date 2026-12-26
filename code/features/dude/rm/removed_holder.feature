@roster:removedmv
Feature: A removed dude keeps its row when the live dude of its name gets a command

  Scenario: Color paints the live dude and the removed dude keeps its row
    * > cd ~/fig
    * > dude dude color red
    * > cat ~/.claude/dude/roster.json
      """
      {
        "doms": {},
        "silos": {
          "dude2": {
            "id": "7f1a2b60-3000-4000-8000-000000003000",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude2",
            "removed": true,
            "was": "dude"
          }
        }
      }
      """

  Scenario: Off stops the live dude and the removed dude keeps its row
    * > cd ~/fig
    * > dude dude off
    * > cat ~/.claude/dude/roster.json
      """
      {
        "doms": {},
        "silos": {
          "dude2": {
            "id": "7f1a2b60-3000-4000-8000-000000003000",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude2",
            "removed": true,
            "was": "dude"
          },
          "dude": {
            "id": "7f1a2b61-3000-4000-8000-000000003001",
            "type": "solo"
          }
        }
      }
      """

  Scenario: A message reaches the live dude and the removed dude keeps its row
    * > cd ~/fig
    * > dude dude hi there
    * > cat ~/.claude/dude/roster.json
      """
      {
        "doms": {},
        "silos": {
          "dude2": {
            "id": "7f1a2b60-3000-4000-8000-000000003000",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude2",
            "removed": true,
            "was": "dude"
          }
        }
      }
      """

  Scenario: A fork of the live dude is made and the removed dude keeps its row
    * > cd ~/fig
    * > dude dude new fork feat
    * > cat ~/.claude/dude/roster.json
      """
      {
        "doms": {},
        "silos": {
          "dude2": {
            "id": "7f1a2b60-3000-4000-8000-000000003000",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude2",
            "removed": true,
            "was": "dude"
          },
          "dude ⑂ feat": {
            "parent": "dude",
            "fork": "feat"
          }
        }
      }
      """
