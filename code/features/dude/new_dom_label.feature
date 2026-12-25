@roster:moving
Feature: A new dom has a folder with its name

  Scenario: The folder of a new dom has the name, then the icon
    * > dude new dom zulu 🦓
    * > dude wren mv zulu
      | moved wren: | dom/zulu  🦓 |

  Scenario: The folder of a new forked dom has both names and no icon
    * > dude new dom plum ⑂ feat
    * > dude wren mv plum ⑂ feat
      | moved wren: | dom/plum ⑂ feat |
