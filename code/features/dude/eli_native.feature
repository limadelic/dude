@roster:checked
Feature: Dude lints the global CLAUDE.md and the PR with eli inside dude

  Scenario: Eli global prints each fault of the global CLAUDE.md and exits 1
    Given the global CLAUDE.md is
      """
      # Core rules

      - a
      - b
      - c
      - d
      - e
      - f
      - g
      - h
      """
    * > dude eli global
      | ~/.claude/CLAUDE.md:10 | Core rules bullets 8 > 7 |

  Scenario: Eli global prints nothing and exits 0 when the global CLAUDE.md is clean
    Given the global CLAUDE.md is
      """
      # Core rules

      - be concise
      """
    * > dude eli global
    * the output is empty

  Scenario: Eli global says what is missing and exits 2 when there is no global CLAUDE.md
    Given the global CLAUDE.md is
      """
      # Core rules

      - be concise
      """
    And the global CLAUDE.md is missing
    * > dude eli global
      | no ~/.claude/CLAUDE.md |

  Scenario: Eli pr prints each fault of the PR and exits 1
    * in the folder "repo"
    * the folder is a git repo on the branch "scratch"
    * > dude eli pr
      | pr/branch is scratch | use wip |

  Scenario: Eli with a word in front of global shows the usage
    * > dude ls eli global
      | Usage: dude FILTERS [COMMAND] |

  Scenario: Eli with a word that is not global or pr shows the usage
    * > dude eli junk
      | Usage: dude FILTERS [COMMAND] |

  Scenario: Ls eli still checks the locals of the dudes
    * > dude ls eli
      | moth.wasp |
      | lichen.fern |
