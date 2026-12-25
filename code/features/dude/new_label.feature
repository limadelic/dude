@roster:moving
Feature: New puts the dude in the place of its dom

  Scenario: A new dude in a plain dom is in its dom with its color
    * > dude new robin dom fig color orange
      | made: robin |
    * > dude dom fig
      | robin | orange |
