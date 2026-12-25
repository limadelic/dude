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

  Scenario: A new solo takes a color in the same line
    * > dude new solo robin dom fig color orange
    * > dude dom fig
      | robin | orange |

  Scenario: A dude cannot go in a removed dom
    * > dude dom fig rm
    * > dude new solo robin dom fig
      | failed: dom fig is removed |
