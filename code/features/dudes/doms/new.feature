Feature: Doms new
  New dom makes a dom, and doms shows it.

  Rule: New makes a dom and doms shows it

    @roster:finches
    Scenario: New makes a dom and shows it
      * > dude new dom zulu 🦓
        | made: 🦓 zulu |
      * > dude doms
        """
        🎳 plum 3
        🔴 fig  3
        🦓 zulu 0
        """

  Rule: A new forked dom hangs under its parent

    @roster:finches
    Scenario: The forked dom hangs under its parent
      * > dude new dom plum ⑂ feat
        | made: plum ⑂ feat |
      * > dude doms
        """
        🎳 plum 3
        └─ feat 0
        🔴 fig  3
        """

  Rule: A new dude can go in the new dom at once

    @roster:finches
    Scenario: A new dude can go in the new dom at once
      * > dude new dom zulu 🦓
        | made: 🦓 zulu |
      * > dude new solo robin dom zulu
        | made: robin |
      * > dude dom zulu solos
        | robin |

  Rule: A dude of a forked dom is not in its parent

    @roster:finches
    Scenario: A new dude in the forked dom is not in its parent
      * > dude new dom plum ⑂ feat
        """
        made: plum ⑂ feat
        """
      * > dude new solo robin dom plum ⑂ feat
        | made: robin |
      * > dude dom plum ⑂ feat
        """
        plum ⑂ feat
          robin
        """
      * > dude dom plum
        """
        🎳 plum
          ~plum
          ~plum.finch
          ~otter
        """

  Rule: The folder of a new dom takes its name

    @roster:moving
    Scenario: The folder of a new dom has the name, then the icon
      * > dude new dom zulu 🦓
        """
        made: 🦓 zulu
        """
      * > dude wren mv zulu
        """
        moved wren: ~/dom/fig  🔴 → dom/zulu  🦓
        moved wren ⑂ dew: ~/dom/fig  🔴 → dom/zulu  🦓
        """

    @roster:moving
    Scenario: The folder of a new forked dom has both names and no icon
      * > dude new dom plum ⑂ feat
        """
        made: plum ⑂ feat
        """
      * > dude wren mv plum ⑂ feat
        """
        moved wren: ~/dom/fig  🔴 → dom/plum ⑂ feat
        moved wren ⑂ dew: ~/dom/fig  🔴 → dom/plum ⑂ feat
        """

  Rule: New makes the dom when the folder of dude is not there yet

    @roster:freenewbare
    Scenario: New makes the dom when the dude folder is not there
      * > dude new dom zulu 🦓
        | made: 🦓 zulu |
      * > dude doms
        """
        🦓 zulu 0
        """

  Rule: A dom that is there, or an unknown parent, is refused

    @roster:finches
    Scenario: A dom that is there fails and does not change
      * > dude new dom plum 🦓
        | plum is there already |
      * > dude doms
        """
        🎳 plum 3
        🔴 fig  3
        """

    @roster:finches
    Scenario: An unknown parent fails and makes nothing
      * > dude new dom gecko ⑂ feat
        | unknown dom: gecko |
      * > dude doms
        """
        🎳 plum 3
        🔴 fig  3
        """
