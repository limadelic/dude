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
    * the exit is 0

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
    * the exit is 0

  Scenario: A part in lower case prints its section and drops the blank lines at the end
    * > dude global baby
    * the screen shows
      """
      ## BABY STEPS

      - break it small 🌊
      """
    * the exit is 0

  Scenario: A heading equal to the words wins over a heading with the words in it
    * > dude global git
    * the screen shows
      """
      # GIT

      - never commit to main

      ## Git flow

      - push the branch when done
      """
    * the exit is 0

  Scenario: Several words name a heading
    * > dude global plan mode
    * the screen shows
      """
      # PLAN MODE

      - never enter plan mode on your own

      ## Plan mode notes

      - use plans as scratch pads
      """
    * the exit is 0

  Scenario: A part in more than one heading names them all and exits 1
    * > dude global plan
      | more than one section named plan: PLAN MODE, Plan mode notes | |
      | exit 1 | |

  Scenario: A name with no heading exits 1
    * > dude global nothing
      | no section named nothing | |
      | exit 1 | |

  Scenario: No global file exits 1
    * the global CLAUDE.md is missing
    * > dude global
      | no global CLAUDE.md | |
      | exit 1 | |

Scenario: A bad byte prints as it is in the file, whole, in a section and with LANG=C
  * the global CLAUDE.md has a bad byte
  * > dude global
  * the output is the global CLAUDE.md bytes
  * > dude global bad
  * the output is the global CLAUDE.md bytes before "# Other"
  * the locale is C
  * > dude global
  * the output is the global CLAUDE.md bytes
  * > dude global bad
  * the output is the global CLAUDE.md bytes before "# Other"
  * the exit is 0

Scenario: A file that cannot be read says so and exits 1
  * the global CLAUDE.md cannot be read
  * > dude global
    | cannot read the global CLAUDE.md | |
    | exit 1 | |

  Scenario: The file prints the same with no locale set
    * the locale is unset
    * > dude global baby
    * the screen shows
      """
      ## BABY STEPS

      - break it small 🌊
      """
    * the exit is 0

  Scenario: A hash line in a code fence is not a heading
    * the global CLAUDE.md is
      """
      # Fenced

      ```
      # not a heading
      ```

      # After

      - later
      """
    * > dude global fenced
    * the screen shows
      """
      # Fenced

      ```
      # not a heading
      ```
      """
    * the exit is 0

  Scenario: A heading inside a code fence is not found
    * the global CLAUDE.md is
      """
      ```
      # not a heading
      ```
      """
    * > dude global not a heading
      | no section named not a heading | |
      | exit 1 | |

Scenario: A fence closes only with its own mark
  * the global CLAUDE.md is
    """
    # Fenced

    ```
    ~~~
    # not a heading
    ```

    # After

    - later
    """
  * > dude global after
  * the screen shows
    """
    # After

    - later
    """
  * the exit is 0

  Scenario: Global never changes the file
    * the global CLAUDE.md is saved
    * > dude global abide
    * the global CLAUDE.md is unchanged

  Scenario: Help lists global
    * > dude --help
      | global [SECTION] | Print the global CLAUDE.md or one section of it |
    * the exit is 0
