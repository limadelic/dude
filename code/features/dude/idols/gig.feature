@roster:roled
Feature: Dude gig prints the gig line of solos

  Scenario: The solos of a set print their own gig line
    * > dude solos gig
      | wren  tends the wren yard |

  Scenario: The dudes of a set print only the gig line of a solo
    * > dude ls gig
      | wren  tends the wren yard |
