@roster:moving
Feature: New puts the dude in the place of its dom

  Scenario: A new dude in a plain dom is in its dom
    * > dude new robin dom fig color orange
      | made: robin |
    * > dude dom fig
      """
      🔴 fig
        robin
        wren
        wren ⑂ dew
      """
