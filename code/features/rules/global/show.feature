@roster:sections
Feature: Global show
  The global is ~/.claude/CLAUDE.md, with sections under headings; an item is a line that starts with a dash, and a row is a line set in under an item.
  Global prints the global, or one section of it.

  Rule: Global prints the whole file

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

  Rule: A part of a heading prints that section

    Scenario: A part of a heading prints that section with its sub sections
      * > dude global abide
        """
        # DELEGATE like a BOSS (ABIDE)

        ## BABY STEPS

        1  break it small 🌊

        ## Haiku

        2  legwork goes to minions
        """

    Scenario: A part in lower case prints its section
      * > dude global baby
        """
        ## BABY STEPS

        1  break it small 🌊
        """

    Scenario: A heading equal to the words wins over a heading with the words in it
      * > dude global git
        """
        # GIT

        1  never commit to main

        ## Git flow

        2  push the branch when done
        """

    Scenario: Several words name a heading
      * > dude global plan mode
        """
        # PLAN MODE

        1  never enter plan mode on your own

        ## Plan mode notes

        2  use plans as scratch pads
        """

    @roster:globalcut
    Scenario: A numbered global section prints its items with their rows
      * > dude global cuts
        """
        # Cuts

        1  first
        2  second
           with a row
        3  third
        4  fourth
        """

  Rule: A dude named like a section is the dude

    Scenario: A new dude named like a heading makes the dude and not the section
      * > dude new git
        | made: git |

    @roster:headed
    Scenario: A message of one word to a dude is sent when a heading has that word
      * > dude @haiku Haiku
        | “Haiku” → sent to haiku |

    @roster:headed
    Scenario: A dude named like a heading wins over the section
      * > dude haiku
        | ok state: idle pid 4242 |

  Rule: With no word global, only a whole heading names a section

    Scenario: A section of the global alone prints like global with its words
      * > dude git
        """
        # GIT

        1  never commit to main

        ## Git flow

        2  push the branch when done
        """

    Scenario: A part of a heading typed alone is read as the name of a dude
      * > dude rule
        """
        no dudes yet, start with: dude yolo
        """

  Rule: A part in more than one heading names them all

    Scenario: A part in more than one heading names them all
      * > dude global plan
        | more than one section named plan: PLAN MODE, Plan mode notes |

  Rule: A name with no heading says so

    Scenario: A name with no heading says so
      * > dude global nothing
        | no section named nothing |

  Rule: No global file says so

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
