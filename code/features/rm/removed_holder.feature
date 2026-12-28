@roster:removedmv
Feature: A removed dude keeps its row when the live dude of its name gets a command

  Scenario: Color paints the live dude and the removed dude keeps its row
    * > cd ~/fig
    * > dude dude color red
      """
      dude is dude2 now
        dude
      """
    * > cat ~/.claude/dude/roster.json
      """
      {
        "doms": {},
        "dudes": {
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
      """
      dude is dude2 now
      off: dude
      """
    * > cat ~/.claude/dude/roster.json
      """
      {
        "doms": {},
        "dudes": {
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
      """
      dude is dude2 now
      “hi there” → sent to dude
      """
    * > cat ~/.claude/dude/roster.json
      """
      {
        "doms": {},
        "dudes": {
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

  Scenario: A fork of a live dude with no row fails and the removed dude keeps its row
    * > cd ~/fig
    * > dude dude new fork feat
      """
        ~dude
        dude
      dude is dude2 now
      failed: dude ⑂ feat: no folder
      """
    * > cat ~/.claude/dude/roster.json
      """
      {
        "doms": {},
        "dudes": {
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
