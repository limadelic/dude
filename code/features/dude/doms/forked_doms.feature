@roster:branched
Feature: A dom can have forks

  Scenario: The forks of a dom hang under it like a tree
    * > dude doms
      """
      🔴 fig  3
      ├─ dew  1
      └─ feat 2
      🌳 oak  1
      └─ feat 1
      """

  Scenario: The last fork in the list closes the tree
    * > dude doms -fork feat
      """
      🔴 fig 3
      └─ dew 1
      🌳 oak 1
      """

  Scenario: Doms with -forks lists only the doms that are no fork
    * > dude doms -forks
      """
      🔴 fig 3
      🌳 oak 1
      """

  Scenario: Doms with a fork suffix lists the forks with that suffix as a tree
    * > dude doms fork feat
      """
      🔴 fig  3
      └─ feat 2
      🌳 oak  1
      └─ feat 1
      """

  Scenario: After forks, a name with a star finds a dom fork by its own name
    * > dude doms forks fe*
      """
      🔴 fig  3
      └─ feat 2
      🌳 oak  1
      └─ feat 1
      """

  Scenario: A removed fork strikes only itself under its live parent
    * > dude dom "fig ⑂ feat" rm
      """
      removed: fig ⑂ feat
      removed: robin
      removed: fig.heron ⑂ feat
      """
    * > dude doms fork feat
      | 🔴 fig  3 |
      | ~└─ feat 1 |

  Scenario: A dom glob before forks prints the same tree as the glob alone
    * > dude doms fig* forks
      """
      🔴 fig  3
      ├─ dew  1
      └─ feat 2
      """
    * > dude doms fig*
      """
      🔴 fig  3
      ├─ dew  1
      └─ feat 2
      """

  Scenario: A dom does not show the dudes of its forked dom
    * > dude dom fig
      """
      🔴 fig
        fig.finch
        fig.heron
        fig.heron ⑂ reed
      """

  Scenario: A forked dom shows only its own dudes, under its full name
    * > dude dom fig ⑂ feat
      """
      fig ⑂ feat
        robin
        fig.heron ⑂ feat
      """

  Scenario: An unknown forked dom fails with its full name
    * > dude dom fig ⑂ gecko
      | failed: unknown dom: fig ⑂ gecko |

  Scenario: The don of a forked dom has no icon
    * > dude dons
      """
      🔴 fig.finch
      gnat
      robin
      🌳 oak.wren
      lark
      """
