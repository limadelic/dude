@roster:roled
Feature: Dude gig prints the gig line of solos

  Scenario: The solos of a set print their own gig line
    * > dude solos gig
      | exit 0 |
    * the screen shows
      """
      wren  tends the wren yard
      """

  Scenario: The silos of a set print only the gig line of a solo
    * > dude silos gig
      | exit 0 |
    * the screen shows
      """
      wren  tends the wren yard
      """

  Scenario: A fork of a solo named alone prints the gig line of its solo
    * > dude silo wren ⑂ sprig gig
      | exit 0 |
    * the screen shows
      """
      wren  tends the wren yard
      """

  Scenario: The cores of a set print nothing, even with a gig line
    * > dude cores gig
      | exit 0 |
    * the screen shows
      """
      """

  Scenario: A core named alone prints nothing, even with a gig line
    * > dude silo otter gig
      | exit 0 |
    * the screen shows
      """
      """
