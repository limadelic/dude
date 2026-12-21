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

  Scenario: The last fork in the list closes the tree
    * > dude doms -fork feat
      | exit 0 |
    * the screen shows
      """
      🔴 fig 3
      └─ dew 1
      🌳 oak 1
      """

  Scenario: Doms with forks lists the forks as a tree under their doms
    * > dude doms forks
      | exit 0 |
    * the screen shows
      """
      🔴 fig  3
      ├─ dew  1
      └─ feat 2
      🌳 oak  1
      └─ feat 1
      """

  Scenario: Doms with -forks lists only the doms that are no fork
    * > dude doms -forks
      | 🔴 fig |
      | 🌳 oak |
      | (⑂) |
      | exit 0 |

  Scenario: Doms with a fork suffix lists the forks with that suffix as a tree
    * > dude doms fork feat
      | exit 0 |
    * the screen shows
      """
      🔴 fig  3
      └─ feat 2
      🌳 oak  1
      └─ feat 1
      """

  Scenario: After forks, a name with a star finds a dom fork by its own name
    * > dude doms forks fe*
      | exit 0 |
    * the screen shows
      """
      🔴 fig  3
      └─ feat 2
      🌳 oak  1
      └─ feat 1
      """

  Scenario: A removed fork strikes only itself under its live parent
    * > dude dom "fig ⑂ feat" rm
      | exit 0 |
    * > dude doms fork feat
      | exit 0 |
      | (~🔴 fig) |
      | 🔴 fig  3 |
      | ~└─ feat |

  Scenario: A dom glob before forks prints the same tree as the glob alone
    * > dude doms fig* forks
      | exit 0 |
    * the screen shows
      """
      🔴 fig  3
      ├─ dew  1
      └─ feat 2
      """
    * > dude doms fig*
      | exit 0 |
    * the screen shows
      """
      🔴 fig  3
      ├─ dew  1
      └─ feat 2
      """

  Scenario: A dom does not show the silos of its forked dom
    * > dude dom fig
      | 🔴 fig |
      | fig.finch |
      | fig.heron ⑂ reed |
      | (robin) |
      | (feat) |
      | exit 0 |

  Scenario: A forked dom shows only its own silos, under its full name
    * > dude dom fig ⑂ feat
      | (fig.finch) |
      | (reed) |
      | exit 0 |
    * the rows come in this order
      | fig ⑂ feat |
      | robin |
      | fig.heron ⑂ feat |

  Scenario: An unknown forked dom fails with its full name
    * > dude dom fig ⑂ gecko
      | unknown dom: fig ⑂ gecko |
      | exit 1 |

  Scenario: The don of a forked dom has no icon
    * > dude dons
      | (🔴 robin) |
      | robin |
      | (🌳 lark) |
      | lark |
