Feature: Stop check of a silo local

  @roster:stops
  Scenario: A local that obeys the rules lets the silo stop
    * > dude local check reef.sage <<< '{"session_id":"sid-reef-sage","cwd":"/","stop_hook_active":false}'
      | (decision) |
      | exit 0 |

  @roster:stops
  Scenario: A local over 40 lines blocks the stop
    * > dude local check dune.sage <<< '{"session_id":"sid-dune-sage","cwd":"/","stop_hook_active":false}'
      | "decision":"block" |
      | local/cap |
      | exit 0 |

  @roster:stops
  Scenario: A silo that was blocked once can stop
    * > dude local check dune.sage <<< '{"session_id":"sid-dune-sage","cwd":"/","stop_hook_active":true}'
      | (decision) |
      | exit 0 |

  @roster:stops
  Scenario: The name of another silo checks nothing
    * > dude local check reef.sage <<< '{"session_id":"sid-dune-sage","cwd":"/","stop_hook_active":false}'
      | (decision) |
      | exit 0 |

  @roster:stops
  Scenario: With no name the local of the session is checked
    * > dude local check <<< '{"session_id":"sid-dune-sage","cwd":"/","stop_hook_active":false}'
      | "decision":"block" |
      | exit 0 |

  @roster:stops
  Scenario: A don over 40 lines blocks its own stop
    * > dude local check bay.reed <<< '{"session_id":"sid-bay-reed","cwd":"/","stop_hook_active":false}'
      | "decision":"block" |
      | local/cap |
      | exit 0 |

  @roster:stops
  Scenario: A session that only borrows the local of its don can stop
    * > dude local check bay <<< '{"session_id":"sid-bay","cwd":"'$HOME/bay'","stop_hook_active":false}'
      | (decision) |
      | exit 0 |
