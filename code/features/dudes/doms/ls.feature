Feature: Doms ls
  Doms lists each dom with its emoji and its count.

  Rule: Each dom shows its emoji and its count

    @roster:finches
    Scenario: Each dom shows its emoji and its count
      * > dude doms
        | 🎳 plum 3 |
        | 🔴 fig  3 |

  Rule: The forks of a dom hang under it like a tree

    @roster:branched
    Scenario: The forks of a dom hang under it like a tree
      * > dude doms
        """
        🔴 fig  3
        ├─ dew  1
        └─ feat 2
        🌳 oak  1
        └─ feat 1
        """

    @roster:branched
    Scenario: The last fork in the list closes the tree
      * > dude doms -fork feat
        """
        🔴 fig 3
        └─ dew 1
        🌳 oak 1
        """

    @roster:branched
    Scenario: A removed fork is not shown under its live parent
      * > dude dom "fig ⑂ feat" rm
        """
        removed: fig ⑂ feat
        removed: robin
        removed: fig.heron ⑂ feat
        """
      * > dude doms fork feat
        | 🔴 fig  3   |

  Rule: Words after doms pick the doms

    @roster:branched
    Scenario: Doms with -forks lists only the doms that are no fork
      * > dude doms -forks
        """
        🔴 fig 3
        🌳 oak 1
        """

    @roster:branched
    Scenario: Doms with a fork suffix lists the forks with that suffix as a tree
      * > dude doms fork feat
        """
        🔴 fig  3
        └─ feat 2
        🌳 oak  1
        └─ feat 1
        """

    @roster:branched
    Scenario: After forks, a name with a star finds a dom fork by its own name
      * > dude doms forks fe*
        """
        🔴 fig  3
        └─ feat 2
        🌳 oak  1
        └─ feat 1
        """

    @roster:branched
    Scenario: doms fig* forks prints the same tree as doms fig*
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
