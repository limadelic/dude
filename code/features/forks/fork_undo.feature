Feature: A fork that did not start leaves nothing

  @roster:locals @claude:broken_then_good
  Scenario: A failed fork is undone and can be tried again
    * > dude otter new fork kit
      """
      🔴 fig
        ~otter
      failed: otter ⑂ kit: the job did not start
      """
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
      """
      # otter

      ## Locals

      - dew: ~/fig/.claude/silos/otter/CLAUDE.local.dew.md
      - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
      """
    * > cat ~/fig/.claude/silos/otter/CLAUDE.local.kit.md
      """
      cat: ~/fig/.claude/silos/otter/CLAUDE.local.kit.md: No such file or directory
      """
    * > dude otter new fork kit
      | made: otter ⑂ kit |
