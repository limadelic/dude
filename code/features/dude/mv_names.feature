@roster:reader
Feature: Mv gives the files of a dude the new name

  Scenario: Mv puts the new name in the files that dude new wrote
    * > dude new walter
      | made: walter |
    * > dude walter mv walt
      | walter is walt now |
    * > cat .claude/dudes/walt/CLAUDE.md
      """
      You are walt.
      """
    * > cat .claude/dudes/walt/CLAUDE.local.md
      """
      # walt
      """
