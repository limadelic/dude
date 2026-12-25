@roster:whoami
Feature: Global prints the global CLAUDE.md, or one section of it

  Background:
    Given the global CLAUDE.md is
      """
      # Rules

      Words before any section.

      # DELEGATE like a BOSS (ABIDE)

      ## BABY STEPS

      - break it small 🌊

      ## Haiku

      - legwork goes to minions

      # GIT

      - never commit to main

      ## Git flow

      - push the branch when done

      # PLAN MODE

      - never enter plan mode on your own

      ## Plan mode notes

      - use plans as scratch pads
      """

  Scenario: Global with no words prints the whole file
    * > dude global
    * the screen shows
      """
      # Rules

      Words before any section.

      # DELEGATE like a BOSS (ABIDE)

      ## BABY STEPS

      - break it small 🌊

      ## Haiku

      - legwork goes to minions

      # GIT

      - never commit to main

      ## Git flow

      - push the branch when done

      # PLAN MODE

      - never enter plan mode on your own

      ## Plan mode notes

      - use plans as scratch pads
      """

  Scenario: A part of a heading prints that section with its sub sections
    * > dude global abide
    * the screen shows
      """
      # DELEGATE like a BOSS (ABIDE)

      ## BABY STEPS

      - break it small 🌊

      ## Haiku

      - legwork goes to minions
      """

  Scenario: A part in lower case prints its section and drops the blank lines at the end
    * > dude global baby
    * the screen shows
      """
      ## BABY STEPS

      - break it small 🌊
      """

  Scenario: A heading equal to the words wins over a heading with the words in it
    * > dude global git
    * the screen shows
      """
      # GIT

      - never commit to main

      ## Git flow

      - push the branch when done
      """

  Scenario: Several words name a heading
    * > dude global plan mode
    * the screen shows
      """
      # PLAN MODE

      - never enter plan mode on your own

      ## Plan mode notes

      - use plans as scratch pads
      """

  Scenario: A part in more than one heading names them all and exits 1
    * > dude global plan
      | more than one section named plan: PLAN MODE, Plan mode notes | |

  Scenario: A name with no heading exits 1
    * > dude global nothing
      | no section named nothing | |

  Scenario: No global file exits 1
    * the global CLAUDE.md is missing
    * > dude global
      | no global CLAUDE.md | |
