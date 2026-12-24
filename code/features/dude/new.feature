@roster:finches
Feature: New makes a silo

  Scenario: New makes the silo and shows it
    * > dude new solo robin dom fig
      | made: robin |
      | exit 0 |
    * > dude dom fig solos
      | robin |

  Scenario: A dom in front of new makes the same silo
    * > dude dom fig new solo robin
      | made: robin |
      | exit 0 |
    * > dude dom fig solos
      | robin |

  Scenario: A silo that is there fails and does not change
    * > dude new solo otter dom fig
      | failed: otter is there already |
      | exit 1 |
    * > dude dom fig
      | (otter) |
    * > dude dom plum
      | otter |

  Scenario Outline: A new solo gets its color in the same sentence
    * > dude <sentence>
      | exit 0 |
    * > dude dom fig
      | robin | orange |
    Examples:
      | sentence                              |
      | new solo robin dom fig color orange   |
      | new solo robin color orange dom fig   |
      | dom fig new solo robin color orange   |

  Scenario: A silo cannot go in a removed dom
    * > dude dom fig rm
      | exit 0 |
    * > dude new solo robin dom fig
      | failed: dom fig is removed |
      | exit 1 |
    * > dude dom fig
      | (robin) |
