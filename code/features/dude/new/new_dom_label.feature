@roster:moving
Feature: A new dom has a folder with its name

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
