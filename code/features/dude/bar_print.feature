@bar_print @roster:barred
Feature: dude bar prints the bar that a session drew

  Scenario: The bar of a session is the status line, byte for byte
    * I am dude
    * the status line of dude runs
    * > dude bar
      | exit 0 | |
    * the output is the status line of dude

  Scenario: The bar keeps the compact window of the status line
    * the status line has a compact window of 180000
    * I am dude
    * the status line of dude runs
    * > dude bar
      | exit 0 | |
    * the output is the status line of dude

  Scenario: The old status line name prints the same bar
    * I am dude
    * the old status line of dude runs
    * > dude bar
      | exit 0 | |
    * the output is the status line of dude

  Scenario: Brain and context print only the brain
    * I am dude
    * the status line of dude runs
    * > dude bar
      | exit 0 | |
    * the output has "🧠"
    * the output has "🌞"
    * > dude bar brain
      | exit 0 | |
    * the output is one line with "🧠"
    * the output has no "🌞"
    * > dude bar context
      | exit 0 | |
    * the output is one line with "🧠"

  Scenario: An off piece is not in the bar and its own word prints it
    * the bar file is
      """
      {
        "pieces": {
          "context": false
        }
      }
      """
    * I am dude
    * the status line of dude runs
    * > dude bar
      | exit 0 | |
    * the output has no "🧠"
    * > dude bar context
      | exit 0 | |
    * the output is one line with "🧠"

  Scenario: A piece with nothing to show says so
    * I am dude
    * the status line of dude runs
    * > dude bar account
      | nothing to show for account | |
      | exit 0 | |

  Scenario: A plain shell prints the bar of dude and not of another dude
    * the status line of dude runs
    * the status line of lark runs with 90% context
    * > dude bar
      | exit 0 | |
    * the output is the status line of dude

  Scenario: A session with no saved bar says so and exits 1
    * I am dude
    * > dude bar
      | no bar yet for this session | |
      | exit 1 | |

  Scenario: A plain shell with no saved bar of dude says so and exits 1
    * > dude bar
      | no bar yet for dude | |
      | exit 1 | |

  Scenario: dude bar leaves status.json as it is
    * I am dude
    * the status line of dude runs
    * the status file is remembered
    * > dude bar
      | exit 0 | |
    * the status file is unchanged

  Scenario: dude bar brain off writes context in bar.json
    * > dude bar brain off
      | brain is off | |
      | exit 0 | |
    * the bar file holds
      """
      {
        "pieces": {
          "context": false
        }
      }
      """

  Scenario: dude bar context off prints brain and writes context in bar.json
    * > dude bar context off
      | brain is off | |
      | exit 0 | |
    * the bar file holds
      """
      {
        "pieces": {
          "context": false
        }
      }
      """

  Scenario: dude bar pomo shows a paused pomo
    Given the pomo is paused
    * I am dude
    * the status line of dude runs
    * > dude bar pomo
      | exit 0 | |
    * the output is one line with "🍅 paused"

  Scenario: dude bar with an open pipe that sends nothing still prints the bar
    * I am dude
    * the status line of dude runs
    * the bar runs with an open pipe that sends nothing
    * the output is the status line of dude
    * the exit is 0

  Scenario: dude bar prints the base of the session from its log
    * I am dude
    * the session log has a request of 65130 tokens
    * the status line has a compact window of 200000
    * the status line of dude runs with 43% context
    * > dude bar
      | exit 0 | |
    * the output is the status line of dude
    * the output has "████▓"
