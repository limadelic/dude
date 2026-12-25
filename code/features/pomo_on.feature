@roster:named
Feature: Pomo on

  Scenario: on starts a work phase and returns at once with its output
    Given a pomo status file
    And the next dude command must return within 5 seconds
    * > dude pomo on
      | pomo started: 25 min (work) |
      | exit 0 |
    Then the pomo bar shows "🍅 ░░░░░░░░░" in red

  Scenario: a second on says the timer runs and starts no other
    Given a pomo status file
    And a pomo timer was started
    * > dude pomo on
      | pomo already running |
      | exit 0 |
    Then the lock holds the pid from before

  Scenario: a live timer.sh in the lock says the timer runs
    Given a pomo status file
    And a stand-in timer.sh is locked
    * > dude pomo on
      | pomo already running |
      | exit 0 |

  Scenario: a dead pid in the lock does not stop the start
    Given a pomo status file
    And the lock holds the pid of a process that has ended
    * > dude pomo on
      | pomo started: 25 min (work) |
      | exit 0 |
    Then the lock holds a new pid

  Scenario: an unknown word prints usage and exits 1
    Given a pomo status file
    * > dude pomo sideways
      | ERROR: pomo does not know sideways |
      | Usage: dude pomo [on] |
      | exit 1 |
