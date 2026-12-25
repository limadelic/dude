@roster:plain
Feature: Dude lints the local of dude in a plain shell with eli

  Scenario: Eli local checks the local of dude when no session is set
    Given the roster paths point into the home
    * > dude eli local
      | local/gig needs a gig line |
      | local/shape "## Plans" is not a section |
      | local/keyed must be "- <key>: <words>" |
    * the exit is 1
