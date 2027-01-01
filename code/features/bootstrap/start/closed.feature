@roster:finches
Feature: A closed folder says what to type to open it

  Scenario: A closed ~/.claude says what to type, and that opens it
    * > chmod u-rwx ~/.claude
    * > dude ls
      | no access to ~/.claude, type: chmod u+rwX |
    * > chmod u+rwX ~/.claude
    * > dude ls
      | 🎳 plum |
      | 1  plum |
