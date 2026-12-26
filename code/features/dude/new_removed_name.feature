@roster:homeless
Feature: New keeps a folder that is there

  Scenario: New refuses a name when a folder of an unknown dude is there
    * > dude new walter
      """
      failed: walter is there already
      """
    * > cat .claude/dudes/walter/notes.md
      """
      keep the rug
      """
