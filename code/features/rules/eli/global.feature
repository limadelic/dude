Feature: Eli global
  Eli global prints each fault of the global.

  Rule: Eli global prints each fault of the global

    @roster:bulleted
    Scenario: Eli global prints each fault of the global CLAUDE.md
      * > dude eli global
        | ~/.claude/CLAUDE.md:10 Core rules bullets 8 > 7 |

    @roster:lean
    Scenario: Eli global prints nothing when the global CLAUDE.md is clean
      * > cat ~/.claude/CLAUDE.md
        """
        # Core rules

        - be concise
        """
      * > dude eli global

    @roster:starred
    Scenario: Eli global names an item that starts with a star in place of a dash
      * > dude eli global
        | ~/.claude/CLAUDE.md:7 Shortcuts mark * is not - |

  Rule: Eli puts nothing in the home

    @roster:ruler
    Scenario: Eli of the global leaves the home as it was
      * > dude eli global
      * > ls -A ~
        """
        .claude
        .zshrc
        lane
        """
      * > ls -A ~/.claude
        """
        CLAUDE.md
        """

  Rule: No global file says what is missing

    @roster:checked
    Scenario: Eli global says what is missing when there is no global CLAUDE.md
      * > ls ~/.claude
        """
        dude
        projects
        """
      * > dude eli global
        | no global yet, write your rules in ~/.claude/CLAUDE.md |

  Rule: Another word shows the usage

    @roster:checked
    Scenario: Eli with a word that is not local or global shows the usage
      * > dude eli junk
        | Usage: dude FILTERS [COMMAND] |
