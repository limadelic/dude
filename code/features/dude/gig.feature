@roster:roled
Feature: Dude gig prints the gig line of solos

  Scenario: The solos of a set print their own gig line
    * > dude solos gig
    * the screen shows
      """
      wren  tends the wren yard
      """

  Scenario: The dudes of a set print only the gig line of a solo
    * > dude ls gig
    * the screen shows
      """
      wren  tends the wren yard
      """

  Scenario: A fork of a solo named alone prints the gig line of its solo
    * > dude wren ⑂ sprig gig
    * the screen shows
      """
      wren  tends the wren yard
      """

  Scenario: The cores of a set print nothing, even with a gig line
    * > dude cores gig
    * the screen shows
      """
      """

  Scenario: A core named alone prints nothing, even with a gig line
    * > dude otter gig
    * the screen shows
      """
      """
