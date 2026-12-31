@roster:waltersfork
Feature: A removed dude keeps its job and its fork when its name is taken

  Scenario: The live walter gets a new name
    * > dude walter mv sage
      """
      walter is walter1 now
      walter ⑂ dew is walter1 ⑂ dew now
      walter is sage now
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
    * > dude walter1 off
      | walter1 is removed, bring it back with: dude walter1 on |
    * > dude walter1 ⑂ dew off
      | off: walter1 ⑂ dew |
    * > dude ls
      | walter |

  Scenario: The live walter cannot move to the name of the removed walter
    * > cp ~/.claude/dude/roster.json ~/before
    * > dude walter mv walter1 dom plum
      """
      walter1 is there already
      """
    * > diff -s ~/before ~/.claude/dude/roster.json
      | are identical |
