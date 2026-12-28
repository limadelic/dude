@roster:finches
Feature: New makes a dude

  Scenario: New makes a solo in a dom and shows it
    * > dude new solo robin dom fig
      | made: robin |
    * > dude dom fig solos
      """
      🔴 fig
        robin
      """

  Scenario: A dude that is there fails and does not change
    * > dude new solo otter dom fig
      | failed: otter is there already |
    * > dude dom fig
      """
      🔴 fig
        ~fig
        ~fig.finch
        ~fig.heron
      """

  Scenario: A new solo shows in its dom
    * > dude new solo robin dom fig
      """
      made: robin
      """
    * > dude dom fig
      """
      🔴 fig
        ~fig
        ~fig.finch
        ~fig.heron
        robin
      """

  Scenario: A dude cannot go in a removed dom
    * > dude dom fig rm
      """
      removed: 🔴 fig
      removed: fig
      removed: fig.finch
      removed: fig.heron
      """
    * > dude new solo robin dom fig
      | failed: dom fig is removed |
