@roster:branched
Feature: A dom can have forks

  Scenario: The forks of a dom hang under it like a tree
    * > dude doms
      | exit 0 |
    * the screen shows
      """
      🔴 fig  3
      ├─ dew  1
      └─ feat 2
      🌳 oak  1
      └─ feat 1
      """

  Scenario: The don of a forked dom has the icon of the parent dom
    * > dude dons
      | 🔴 | robin |
      | 🌳 | lark |
