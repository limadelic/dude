Feature: Gig
  A solo is the one dude that works for all doms, and its gig is its job.
  Gig prints the gig line of a solo.

  Rule: A solo prints its gig line

    @roster:roled
    Scenario: The solos of a set print their own gig line
      * > dude solos gig
        | wren  tends the wren yard |

    @roster:roled
    Scenario: The dudes of a set print only the gig line of a solo
      * > dude ls gig
        | wren  tends the wren yard |

  Rule: A fork prints the gig line of its parent

    @roster:roledgone
    Scenario: A fork of a removed dude prints the gig line of its parent
      * > dude wren ⑂ sprig gig
        | wren  tends the wren yard |

  Rule: Gig of a removed dude says how to bring it back

    @roster:roledgone
    Scenario: A removed dude has no gig line
      * > dude wren gig
        | wren is removed, bring it back with: dude wren on |
