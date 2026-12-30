@roster:walters
Feature: Mv of a live dude sets the removed dude of its name aside

  Scenario: The live walter gets a new name and the removed one is walter1
    * > dude walter mv sage
      """
      walter is walter1 now
      walter is sage now
      """
    * > dude ls
      """
      ❔ no dom
        1  sage
        ~2  walter1
      """
    * > cat ~/.claude/dude/roster.json
      """
      {
        "dudes": {
          "walter1": {
            "id": "7f1a2b70-3000-4000-8000-000000003010",
            "type": "solo",
            "removed": true,
            "was": "walter"
          }
        },
        "doms": {
          "plum": {
            "label": "$HOME/dom/plum  🎳",
            "path": "$HOME/plum"
          }
        }
      }
      """

  Scenario: The live walter moves to plum and the removed one is walter1
    * > dude walter mv dom plum
      """
      walter is walter1 now
      moved walter: no dom → ~/dom/plum  🎳
      """
    * > cat ~/.claude/jobs/7f1a2b71/state.json
      | "name": "walter" |
      | "cwd": "$HOME/dom/plum  🎳" |
    * > cat ~/.claude/dude/roster.json
      """
      {
        "dudes": {
          "walter1": {
            "id": "7f1a2b70-3000-4000-8000-000000003010",
            "type": "solo",
            "removed": true,
            "was": "walter"
          }
        },
        "doms": {
          "plum": {
            "label": "$HOME/dom/plum  🎳",
            "path": "$HOME/plum"
          }
        }
      }
      """

  @roster:waltersfork
  Scenario: The fork of the removed walter stays with walter1
    * > dude walter mv sage dom plum
      """
      walter is walter1 now
      walter ⑂ dew is walter1 ⑂ dew now
      walter is sage now
      moved sage: no dom → ~/dom/plum  🎳
      """
    * > cat ~/.claude/jobs/7f1a2b71/state.json
      | "name": "sage" |
      | "cwd": "$HOME/dom/plum  🎳" |
    * > cat ~/.claude/dude/roster.json
      """
      {
        "dudes": {
          "walter1 ⑂ dew": {
            "id": "7f1a2b72-3000-4000-8000-000000003012",
            "type": "solo",
            "fork": "dew",
            "parent": "walter1"
          },
          "walter1": {
            "id": "7f1a2b70-3000-4000-8000-000000003010",
            "type": "solo",
            "removed": true,
            "was": "walter"
          }
        },
        "doms": {
          "plum": {
            "label": "$HOME/dom/plum  🎳",
            "path": "$HOME/plum"
          }
        }
      }
      """
