@roster:homeless
Feature: New keeps a folder that is there

  Scenario: New refuses the name of a removed dude whose home is not known
    * > dude new walter
      """
      failed: walter is there already
      """
    * > cat .claude/dudes/walter/notes.md
      """
      keep the rug
      """
