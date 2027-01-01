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

  Scenario: Mv puts the new name in the files of a dude with a fork
    * > dude new walter
      | made: walter |
    * > dude walter new fork kit
      | made: walter ⑂ kit |
    * > dude walter mv jeff
      | walter is jeff now             |
      | walter ⑂ kit is jeff ⑂ kit now |
    * > cat .claude/dudes/jeff/CLAUDE.md
      """
      You are jeff.
      """
    * > cat .claude/dudes/jeff/CLAUDE.local.md
      | ## Locals |
      | - kit:     |
      | # jeff     |
