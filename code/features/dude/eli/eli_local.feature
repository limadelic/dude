@roster:whoami
Feature: Dude lints the local of this session with eli inside dude

  @dude:sprig
  Scenario: Eli local prints each fault of the local of this session
    * > dude eli local
      | local/shape "## Plans" must come right after "## Riley" |
      | local/keyed must be "- <key>: <words>" |

  @roster:tidy @dude:dusk
  Scenario: Eli local prints nothing when the local of this session is clean
    * > dude eli local

  @dude:dusk
  Scenario: Eli local says where the local should be when the file is not there
    * > dude eli local
      | no local at ~/fig/.claude/silos/dusk/CLAUDE.local.md |

  Scenario: Eli local with a word in front shows the usage
    * > dude ls eli local
      | Usage: dude FILTERS [COMMAND] |

  Scenario: Eli local with a name in front or behind lints that dude like eli does
    * > dude lark eli local
      """
      0 of 1 fail, 1 has no local
      """
    * > dude eli local lark
      """
      0 of 1 fail, 1 has no local
      """
