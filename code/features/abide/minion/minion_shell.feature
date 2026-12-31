Feature: A minion and its shell

  @minion @roster:stops @jobs:new_minion
  Scenario: A minion runs a command in the background
    * > ls &
      | no shell in the background for a minion: run it in the foreground, or report |

  @minion @roster:stops @jobs:new_minion
  Scenario: A minion runs a command in the foreground
    * > echo the dude abides
      | the dude abides |
