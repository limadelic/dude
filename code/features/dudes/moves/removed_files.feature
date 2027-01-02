@roster:waltersfork
Feature: A removed dude keeps its job and its fork when its name is taken

  Scenario: The live walter gets a new name
    * > dude walter mv sage
      """
      walter is walter1 now
      walter ⑂ dew is walter1 ⑂ dew now
      walter is sage now
      """
    * > jq -r .name ~/.claude/jobs/7f1a2b70/state.json
      """
      walter1
      """
    * > jq -r .name ~/.claude/jobs/7f1a2b72/state.json
      """
      walter1 ⑂ dew
      """
    * > jq -r .name ~/.claude/jobs/7f1a2b71/state.json
      """
      sage
      """
    * > dude walter1 off
      | walter1 is removed, bring it back with: dude walter1 on |
    * > dude walter1 ⑂ dew off
      | off: walter1 ⑂ dew |
    * > dude ls
      | sage |

  Scenario: The live walter moves to plum
    * > dude walter mv dom plum
      """
      walter is walter1 now
      walter ⑂ dew is walter1 ⑂ dew now
      moved walter: no dom → ~/dom/plum  🎳
      """
    * > jq -r .name ~/.claude/jobs/7f1a2b70/state.json
      """
      walter1
      """
    * > jq -r .name ~/.claude/jobs/7f1a2b72/state.json
      """
      walter1 ⑂ dew
      """
    * > jq -r .name ~/.claude/jobs/7f1a2b71/state.json
      """
      walter
      """
    * > dude walter1 off
      | walter1 is removed, bring it back with: dude walter1 on |
    * > dude walter1 ⑂ dew off
      | off: walter1 ⑂ dew |
    * > dude ls
      | walter |

  Scenario: The live walter cannot move to the name of the removed walter
    * > dude walter mv walter1 dom plum
      """
      walter1 is there already
      """
    * > dude ls
      """
      ❔ no dom
        1  walter
        2  walter ⑂ dew
      """
    * > jq -r .name ~/.claude/jobs/7f1a2b70/state.json
      """
      walter
      """
    * > jq -r .name ~/.claude/jobs/7f1a2b71/state.json
      """
      walter
      """
    * > jq -r .name ~/.claude/jobs/7f1a2b72/state.json
      """
      walter ⑂ dew
      """
    * > jq -r '.silos|keys[]' ~/.claude/dude/roster.json
      """
      walter
      walter ⑂ dew
      """
    * > jq -r '.silos.walter.removed' ~/.claude/dude/roster.json
      """
      true
      """
    * > jq -r '.silos["walter ⑂ dew"].parent' ~/.claude/dude/roster.json
      """
      walter
      """
