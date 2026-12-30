@roster:roled
Feature: A plain shell cuts or sets the items of another dude by number

  Scenario: A plain shell cuts the items of another dude
    * > dude lark todos rm 1
    * > dude lark todos
      | lark |
      | no todos |

  @roster:plum
  Scenario: A cut by number in a plain shell prints its path like set does
    * > cd ~/plum/figs
    * > dude set role nest
      """
      ~/plum/CLAUDE.local.md
      """
    * > dude todos rm 1
      """
      ~/plum/CLAUDE.local.md
      """
    * > cat ~/plum/CLAUDE.local.md
      """
      - water the sprouts

      ## Todo
      """
