Feature: Global

  Rule: Eli global prints each fault of the global

    @roster:checked @roster:bulleted
    Scenario: Eli global prints each fault of the global CLAUDE.md
      * > dude eli global
        | ~/.claude/CLAUDE.md:10 Core rules bullets 8 > 7 |

    @roster:checked @roster:lean
    Scenario: Eli global prints nothing when the global CLAUDE.md is clean
      * > cat ~/.claude/CLAUDE.md
        """
        # Core rules

        - be concise
        """
      * > dude eli global

    @roster:checked @roster:starred
    Scenario: Eli global names a shortcut marked with a star in place of a dash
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

  Rule: Ls eli still checks the locals

    @roster:checked
    Scenario: Ls eli still checks the locals of the dudes
      * > dude ls eli
        | 🦋 moth                                          |
        | ~moth.wasp                                        |
        | CLAUDE.local.md:2 local/nodate has a date         |
        | moth.wasp ⑂ sting                                 |
        | CLAUDE.local.sting.md:1 local/shape a fork        |
        | CLAUDE.local.sting.md:2 local/keylen key has more |
        | 🍄 lichen                                         |
        | ~lichen.fern                                      |
        | CLAUDE.local.md:2 local/keylen key has more       |
        | 3 of 6 fail, 1 has no local                       |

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
    Scenario: Eli with a word that is not global or pr shows the usage
      * > dude eli junk
        | Usage: dude FILTERS [COMMAND] |
