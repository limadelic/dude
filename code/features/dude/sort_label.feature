@roster:moving
Feature: Sort puts the rows of a dom under its label

  Scenario: A row under the folder of the dom goes to the label
    * the row of "wren" is under the folder "fig"
    * > dude dom fig sort
      | exit 0 |
    * the row of "wren" is under the label "dom/fig  🔴"
    * the agents screen has these numbers
      | 1 | wren |
      | 2 | wren ⑂ dew |

  Scenario: A row in a folder of the dom keeps that folder under the label
    * the row of "wren" is under the folder "fig/nest"
    * > dude dom fig sort
      | exit 0 |
    * the row of "wren" is under the label "dom/fig  🔴/nest"

  Scenario: A row with no transcript yet does not stop the sort
    * the row of "wren" is under the folder "fig"
    * the row of "wren ⑂ dew" is under the folder "fig"
    * the row of "wren" has no transcript
    * > dude dom fig sort
      | exit 0 |
    * the row of "wren ⑂ dew" is under the label "dom/fig  🔴"

  Scenario: A row of another dom stays
    * the row of "wren" is under the folder "fig"
    * > dude dom plum sort
      | exit 0 |
    * the session of "wren" is in the folder "fig"
