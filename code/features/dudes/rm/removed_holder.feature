@roster:removedmv
Feature: A removed dude keeps its row when the live dude of its name gets a command

  Scenario: Color paints the live dude and the removed dude keeps its row
    * > cd ~/fig
    * > dude dude color red
      """
      dude is dude2 now
        dude
      """
    * > jq .doms ~/.claude/dude/roster.json
      """
      {}
      """
    * > jq -r '.dudes|keys[]' ~/.claude/dude/roster.json
      """
      dude2
      """
    * > jq -r '.dudes.dude2.removed' ~/.claude/dude/roster.json
      """
      true
      """
    * > jq -r '.dudes.dude2.was' ~/.claude/dude/roster.json
      """
      dude
      """
    * > jq -r .dudes.dude2.home ~/.claude/dude/roster.json
      """
      ~/fig/.claude/dudes/dude2
      """
    * > dude dude2 off
      | dude2 is removed, bring it back with: dude dude2 on |

  Scenario: Off stops the live dude and the removed dude keeps its row
    * > cd ~/fig
    * > dude dude off
      """
      dude is dude2 now
      off: dude
      """
    * > jq -r '.dudes|keys[]' ~/.claude/dude/roster.json
      """
      dude
      dude2
      """
    * > jq -r '.dudes.dude2.removed' ~/.claude/dude/roster.json
      """
      true
      """
    * > jq -r '.dudes.dude2.was' ~/.claude/dude/roster.json
      """
      dude
      """
    * > jq -r .dudes.dude2.home ~/.claude/dude/roster.json
      """
      ~/fig/.claude/dudes/dude2
      """
    * > dude dude on
      | on: dude |
    * > dude dude2 off
      | dude2 is removed, bring it back with: dude dude2 on |

  Scenario: A message reaches the live dude and the removed dude keeps its row
    * > cd ~/fig
    * > dude dude hi there
      """
      dude is dude2 now
      “hi there” → sent to dude
      """
    * > jq -r '.dudes|keys[]' ~/.claude/dude/roster.json
      """
      dude2
      """
    * > jq -r '.dudes.dude2.removed' ~/.claude/dude/roster.json
      """
      true
      """
    * > jq -r '.dudes.dude2.was' ~/.claude/dude/roster.json
      """
      dude
      """
    * > jq -r .dudes.dude2.home ~/.claude/dude/roster.json
      """
      ~/fig/.claude/dudes/dude2
      """
    * > dude dude2 off
      | dude2 is removed, bring it back with: dude dude2 on |

  Scenario: A fork of a live dude with no row fails and the removed dude keeps its row
    * > cd ~/fig
    * > dude dude new fork feat
      """
        dude
      dude is dude2 now
      dude ⑂ feat: no folder
      """
    * > jq -r '.dudes|keys[]' ~/.claude/dude/roster.json
      """
      dude2
      """
    * > jq -r '.dudes.dude2.removed' ~/.claude/dude/roster.json
      """
      true
      """
    * > jq -r '.dudes.dude2.was' ~/.claude/dude/roster.json
      """
      dude
      """
    * > jq -r .dudes.dude2.home ~/.claude/dude/roster.json
      """
      ~/fig/.claude/dudes/dude2
      """
    * > dude dude2 off
      | dude2 is removed, bring it back with: dude dude2 on |
