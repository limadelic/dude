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
      """
    * > jq -r '.dudes|keys[]' ~/.claude/dude/roster.json
      """
      walter1
      """
    * > jq -r '.dudes.walter1.removed' ~/.claude/dude/roster.json
      """
      true
      """
    * > jq -r '.dudes.walter1.was' ~/.claude/dude/roster.json
      """
      walter
      """
    * > dude walter1 off
      | walter1 is removed, bring it back with: dude walter1 on |

  Scenario: The live walter moves to plum and the removed one is walter1
    * > dude walter mv dom plum
      """
      walter is walter1 now
      moved walter: no dom → ~/dom/plum  🎳
      """
    * > dude ls
      | walter |
    * > jq -r '.dudes|keys[]' ~/.claude/dude/roster.json
      """
      walter1
      """
    * > jq -r '.dudes.walter1.removed' ~/.claude/dude/roster.json
      """
      true
      """
    * > jq -r '.dudes.walter1.was' ~/.claude/dude/roster.json
      """
      walter
      """
    * > jq -r .cwd ~/.claude/jobs/7f1a2b71/state.json
      """
      ~/dom/plum  🎳
      """
    * > dude walter1 off
      | walter1 is removed, bring it back with: dude walter1 on |

  @roster:waltersfork
  Scenario: The fork of the removed walter stays with walter1
    * > dude walter mv sage dom plum
      """
      walter is walter1 now
      walter ⑂ dew is walter1 ⑂ dew now
      walter is sage now
      moved sage: no dom → ~/dom/plum  🎳
      """
    * > dude ls
      | sage |
    * > jq -r '.dudes|keys[]' ~/.claude/dude/roster.json
      """
      walter1
      walter1 ⑂ dew
      """
    * > jq -r '.dudes["walter1 ⑂ dew"].parent' ~/.claude/dude/roster.json
      """
      walter1
      """
    * > jq -r .name ~/.claude/jobs/7f1a2b71/state.json
      """
      sage
      """
    * > jq -r .cwd ~/.claude/jobs/7f1a2b71/state.json
      """
      ~/dom/plum  🎳
      """
    * > dude walter1 off
      | walter1 is removed, bring it back with: dude walter1 on |
