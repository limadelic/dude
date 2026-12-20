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
