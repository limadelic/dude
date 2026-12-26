@roster:plain
Feature: Dude lints the local of dude in a plain shell with eli

  Scenario: Eli local checks the local of dude when no session is set
    * > dude eli local
      | local/gig needs a gig line |
      | local/shape "## Plans" is not a section |
      | local/keyed must be "- <key>: <words>" |

  Scenario: Eli local prints the home as ~
    * > dude eli local
      | ~/fig/.claude/silos/dude/CLAUDE.local.md:1 local/gig needs a gig line |
      | ~/fig/.claude/silos/dude/CLAUDE.local.md:3 local/shape "## Plans" is not a section, use "## Locals", "## Riley", "## Todo" or "## Rules" |
      | ~/fig/.claude/silos/dude/CLAUDE.local.md:5 local/keyed must be "- <key>: <words>" |

  @roster:plainless
  Scenario: Eli local with no local file says so
    * > dude eli local
      | no local at ~/fig/.claude/silos/dude/CLAUDE.local.md |
