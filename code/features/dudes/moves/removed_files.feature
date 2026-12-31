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

  Scenario: The live walter cannot move to the name of the removed walter
    * > dude walter mv walter1 dom plum
      """
      walter1 is there already
      """
