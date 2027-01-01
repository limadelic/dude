@roster:removedmv
Feature: A removed dude keeps its row when the live dude of its name gets a command

  Scenario: Color paints the live dude and the removed dude keeps its row
    * > cd ~/fig
    * > dude dude color red
      """
      dude is dude2 now
        dude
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
    * > dude dude2 off
      | dude2 is removed, bring it back with: dude dude2 on |

  Scenario: A fork of a removed dude is refused, not sent
    * > cd ~/fig
    * > dude "dude2 ⑂ nope" hello there
      | no dude named dude2 ⑂ nope |
    * > dude "dude2 ⑂ nope" on
      | no dude named dude2 ⑂ nope |
