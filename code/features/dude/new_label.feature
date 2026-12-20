@roster:moving
Feature: New puts the silo in the place of its dom

  Scenario: A new silo in a forked dom is in the folder of that dom, in its order
    * > dude silo wren move fig ⑂ feat
    * > dude new solo robin dom fig ⑂ feat
      | made: robin |
      | (moved) |
      | exit 0 |
    * the session of "robin" is in the folder "dom/fig ⑂ feat"
    * the agents screen has these numbers
      | 1 | robin |
      | 2 | wren |
      |   | wren ⑂ dew |
