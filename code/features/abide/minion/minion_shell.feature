Feature: A minion and its shell

  @minion @roster:stops @jobs:new_minion
  Scenario: A minion cannot run a command in the background
    * > ls &
      | no shell in the background for a minion: run it in the foreground, or report |

  @minion @roster:stops @jobs:new_minion
  Scenario: A minion runs a command in the foreground
    * > echo the dude abides
      | the dude abides |

  @minion @roster:stops @jobs:late_minion
  Scenario: A minion with 5 seconds left cannot run a longer command
    * > sleep 20
      | time is up for this command, take a smaller one |
