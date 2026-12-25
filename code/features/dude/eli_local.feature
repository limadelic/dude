@roster:whoami
Feature: Dude lints the local of this session with eli inside dude

  Scenario: Eli local prints each fault of the local of this session and exits 1
    * I am lark ⑂ sprig
    * > dude eli local
      | local/shape "## Plans" must come right after "## Riley" |
      | local/keyed must be "- <key>: <words>" |
      | exit 1 |

  Scenario: Eli local prints nothing and exits 0 when the local of this session is clean
    Given the local "fig/.claude/silos/dusk/CLAUDE.local.md" is
      """
      # dusk

      ## Riley

      - gig: keep the tide low

      ## Todo

      - water: the sprouts

      ## Rules

      - damp: keep the sprouts damp
      """
    * I am dusk
    * > dude eli local
    * the output is empty
    * the exit is 0

  Scenario: Eli local says there is no local and exits 1 when the session has none
    * I am dusk
    * > dude eli local
      | No local for dusk: ask dude to add your row. |
    * the exit is 1

  Scenario: Eli local with a word in front shows the usage
    * > dude ls eli local
      | Usage: dude FILTERS [COMMAND] |
    * the exit is 1

  Scenario: Eli local with a name in front shows the usage
    * > dude heron eli local
      | Usage: dude FILTERS [COMMAND] |
    * the exit is 1

  Scenario: A false eli on the PATH is not run by eli or eli local
    Given a false eli program is on the PATH
    And the roster paths point into the home
    * > dude eli
    * > dude eli local
    * the file "eli_ran" is not in the home
