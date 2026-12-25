@roster:named
Feature: Pomo on

  @pomo:none
  Scenario: On starts a work phase and returns at once
    * > dude pomo on
      | pomo started: 25 min (work) |
    * > dude pomo
      | 🍅 ░░░░░░░░░ |

  @pomo:none
  Scenario: A second on says the timer runs
    * > dude pomo on
      | pomo started: 25 min (work) |
    * > dude pomo on
      | pomo already running |

  Scenario: An unknown word prints usage
    * > dude pomo sideways
      | ERROR: pomo does not know sideways |
      | Usage: dude pomo [on] |
