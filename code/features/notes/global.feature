@roster:sections
Feature: Global prints the global CLAUDE.md, or one section of it

  Scenario: Global with no words prints the whole file
    * > dude global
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
      """
      # DELEGATE like a BOSS (ABIDE)

      ## BABY STEPS

      - break it small 🌊

      ## Haiku

      - legwork goes to minions
      """

  Scenario: A part in lower case prints its section
    * > dude global baby
      """
      ## BABY STEPS

      - break it small 🌊
      """

  Scenario: A section of the global alone prints like global with its words
    * > dude git
      """
      # GIT

      - never commit to main

      ## Git flow

      - push the branch when done
      """

  Scenario: A new dude named like a heading makes the dude and not the section
    * > dude new git
      | made: git |

  Scenario: A heading equal to the words wins over a heading with the words in it
    * > dude global git
      """
      # GIT

      - never commit to main

      ## Git flow

      - push the branch when done
      """

  Scenario: Several words name a heading
    * > dude global plan mode
      """
      # PLAN MODE

      - never enter plan mode on your own

      ## Plan mode notes

      - use plans as scratch pads
      """

  Scenario: A part in more than one heading names them all
    * > dude global plan
      | more than one section named plan: PLAN MODE, Plan mode notes |

  Scenario: A name with no heading says so
    * > dude global nothing
      | no section named nothing |

  @roster:headed
  Scenario: A message of one word to a dude is sent when a heading has that word
    * > dude @haiku Haiku
      | “Haiku” → sent to haiku |

  Scenario: A part of a heading alone is not a section
    * > dude rule
      | Usage: |

  @roster:headed
  Scenario: A dude named like a heading wins over the section
    * > dude haiku
      | ok state: idle pid 4242 |

  @roster:checked
  Scenario: No global file says so
    * > dude global
      | no global yet, write your rules in ~/.claude/CLAUDE.md |

  @roster:none
  Scenario: No global file says so from an empty home
    * > dude global
      | no global yet, write your rules in ~/.claude/CLAUDE.md |
    * > dude global short
      | no global yet, write your rules in ~/.claude/CLAUDE.md |

  @dude:sprig @roster:whoami
  Scenario: The caller's rules come first, then the global rules that no local key has
    * > dude rules
      """
      lark ⑂ sprig
      1  keep the sprouts damp
      global
      - names: one word
      """

  @dude:sprig @roster:whoami
  Scenario: A named dude gets its local section only
    * > dude sprig rules
      """
      lark ⑂ sprig
      1  keep the sprouts damp
      """

  @roster:plainrules
  Scenario: A caller with no name gets the global rules with their rows
    * > dude rules
      """
      global
      - keep the sprouts damp: twice a day
        or more when it is hot
      - names: one word
      """
