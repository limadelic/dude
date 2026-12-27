Feature: A color with no name acts on the dude named dude

  @roster:byname
  Scenario Outline: Color with no dude named dude says so
    * > dude <sentence>
      | failed: no dude named dude |

    Examples:
      | sentence     |
      | color        |
      | color orange |

  @roster:duded
  Scenario: Color shows the color of dude
    * > dude color
      | default |

  @roster:duded
  Scenario: A color paints dude
    * > dude color orange
      | elm |
      |   dude |
    * > dude color
      | orange |
