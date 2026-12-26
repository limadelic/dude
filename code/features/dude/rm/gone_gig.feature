@roster:roledgone
Feature: A fork whose parent is removed

  Scenario: A fork of a removed dude prints the gig line of its parent
    * > dude wren ⑂ sprig gig
      | wren  tends the wren yard |

  Scenario: A removed dude has no gig line
    * > dude wren gig
      | failed: no dude named wren |

  Scenario: A fork of a removed idol prints the role line of its parent
    * > dude rec.benito ⑂ pup role
      | benito  walks the dogs |
