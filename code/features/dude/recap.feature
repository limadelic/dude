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
      dude recap  # Before a compact, save what you typed in the local (dude hooks on runs it)
      """

    Examples:
      | word  |
      | donny |
      | nope  |
