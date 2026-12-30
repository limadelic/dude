@roster:tworemoved
Feature: -rm brings back the last of two removed dudes of one name

  Scenario: -rm takes the last removed dude and leaves the other removed
    * > dude ls
      """
        ~1  dude1
        ~2  dude2
      """
    * > dude -rm dude
      """
      back: dude2
      """
    * > dude ls
      """
        ~1  dude1
        2  dude2
      """
    * > cat ~/.claude/dude/roster.json
      """
      {
        "doms": {},
        "dudes": {
          "dude1": {
            "id": "7f1a2b62-3000-4000-8000-000000003002",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude1",
            "removed": true,
            "was": "dude"
          },
          "dude2": {
            "id": "7f1a2b63-3000-4000-8000-000000003003",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude2"
          }
        }
      }
      """
