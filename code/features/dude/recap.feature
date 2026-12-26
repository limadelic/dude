@roster:roosts
Feature: Local after a compaction

  @hook:compact
  Scenario: After a compaction
    * > dude local
      | Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.md. |

  @hook:recap
  Scenario: A recap after a compaction
    * > dude recap
      | Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.md. |

  @hook:precompact
  Scenario: Before a compaction
    * > dude local
      | The local at ~/dune/.claude/dudes/sage/CLAUDE.local.md holds all state. Keep only this path. |

  @hook:recap
  Scenario: Recap line prints where the local is
    * > dude recap line
      | Your local: ~/dune/.claude/dudes/sage/CLAUDE.local.md. |

  Scenario: Recap guard prints nothing
    * > dude recap guard
      """
      """

  Scenario Outline: A word after recap gives its usage, for <word>
    * > dude recap <word>
      """
      dude recap  # Give a session its local
      """

    Examples:
      | word  |
      | donny |
      | nope  |
