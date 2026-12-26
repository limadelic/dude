@roster:homeless
Feature: New refuses the name of a removed dude

  Scenario: New refuses a removed name and the folder keeps its files
    * > dude new walter
      """
      failed: walter is there already
      """
    * > cat .claude/dudes/walter/notes.md
      """
      keep the rug
      """
