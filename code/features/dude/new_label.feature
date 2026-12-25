@roster:moving
Feature: New puts the dude in the place of its dom

  Scenario: A new dude in a forked dom is in the folder of that dom, in its order
    * > dude wren mv fig ⑂ feat
    * > dude new solo robin dom fig ⑂ feat
      | made: robin |
      | (moved) |
      | exit 0 |
    * the session of "robin" is in the folder "dom/fig ⑂ feat"
    * the agents screen has these numbers
      | 1 | robin |
      | 2 | wren |
      |   | wren ⑂ dew |

  Scenario: A new dude in a plain dom is in its dom with its color and home
    * > dude new robin dom fig color orange
      | made: robin |
      | exit 0 |
    * the job of "robin" is under the label "dom/fig  🔴"
    * the roster row of "robin" is
      | id   | 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d |
      | dom  | fig |
      | type | solo |
      | home | $HOME/fig/.claude/dudes/robin |
    * these files are in the home
      | fig/.claude/dudes/robin/CLAUDE.md |
    * > dude dom fig
      | robin | orange |
