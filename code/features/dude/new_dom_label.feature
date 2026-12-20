@roster:moving
Feature: A new dom has a folder with its name

  Scenario: The folder of a new dom has the name, then the icon
    * in the folder "zulu"
    * > dude new dom zulu 🦓
    * > dude silo wren move zulu
      | moved wren: | dom/zulu  🦓 |

  Scenario: The folder of a new forked dom has both names and no icon
    * > dude new dom plum ⑂ feat
    * > dude silo wren move plum ⑂ feat
      | moved wren: | dom/plum ⑂ feat |
