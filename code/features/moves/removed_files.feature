@roster:waltersfork
Feature: A removed dude keeps its job and its fork when its name is taken

  Scenario: The live walter gets a new name
    * > dude walter mv sage
      """
      walter is walter1 now
      walter ⑂ dew is walter1 ⑂ dew now
      walter is sage now
      """
    * > cat ~/.claude/jobs/7f1a2b70/state.json
      | "name": "walter1" |
    * > cat ~/.claude/jobs/7f1a2b72/state.json
      | "name": "walter1 ⑂ dew" |
    * > cat ~/.claude/jobs/7f1a2b71/state.json
      | "name": "sage" |

  Scenario: The live walter moves to plum
    * > dude walter mv dom plum
      """
      walter is walter1 now
      walter ⑂ dew is walter1 ⑂ dew now
      moved walter: no dom → ~/dom/plum  🎳
      """
    * > cat ~/.claude/jobs/7f1a2b70/state.json
      | "name": "walter1" |
    * > cat ~/.claude/jobs/7f1a2b72/state.json
      | "name": "walter1 ⑂ dew" |
    * > cat ~/.claude/jobs/7f1a2b71/state.json
      | "name": "walter" |

  Scenario: The name that the removed walter gets is taken
    * > dude walter mv walter1 dom plum
      """
      failed: walter1 is there already
      """
    * > cat ~/.claude/jobs/7f1a2b70/state.json
      | "name": "walter" |
    * > cat ~/.claude/jobs/7f1a2b72/state.json
      | "name": "walter ⑂ dew" |
    * > cat ~/.claude/jobs/7f1a2b71/state.json
      | "name": "walter" |
    * > cat ~/.claude/dude/roster.json
      """
      {
        "silos": {
          "walter": {
            "id": "7f1a2b70-3000-4000-8000-000000003010",
            "type": "solo",
            "removed": true
          },
          "walter ⑂ dew": {
            "id": "7f1a2b72-3000-4000-8000-000000003012",
            "type": "solo",
            "fork": "dew",
            "parent": "walter"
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
