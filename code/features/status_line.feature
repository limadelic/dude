@status_line
Feature: Status line

  Scenario Outline: Context section
    Given <percent>% context usage
    Then the "Context" section shows "<🧠 bar>" in <color>

    Examples:
      | percent | 🧠 bar       | color  |
      | 0       | 🧠 ░░░░░░░░░ | green  |
      | 10      | 🧠 █░░░░░░░░ | green  |
      | 50      | 🧠 █████░░░░ | yellow |
      | 90      | 🧠 ████████░ | red    |

  Scenario: Context bar keeps the base of the session
    Given CLAUDE_CODE_AUTO_COMPACT_WINDOW is 200000
    And the session log has a request of 16700 tokens
    And the session is at 150300 input tokens
    Then the "Context" section shows "🧠 █▓▓▓▓▓▓▓░" in red

  Scenario: The base is the first request, not the first tick
    Given CLAUDE_CODE_AUTO_COMPACT_WINDOW is 200000
    And the session log has a request of 65130 tokens
    And the session is at 100200 input tokens
    Then the "Context" section shows "🧠 ████▓░░░░" in yellow

  Scenario Outline: A lost status file does not move the base
    Given CLAUDE_CODE_AUTO_COMPACT_WINDOW is 200000
    And the session log has a request of 65130 tokens
    And the session is at 65130 input tokens
    Then the "Context" section shows "🧠 ████░░░░░" in yellow
    Given the session is at 72256 input tokens
    When the status file is <state>
    Then the "Context" section shows "🧠 ████▓░░░░" in yellow

    Examples:
      | state   |
      | broken  |
      | missing |

  Scenario: Context bar grows from a base that was stale
    Given CLAUDE_CODE_AUTO_COMPACT_WINDOW is 200000
    And the session log has a request of 63460 tokens
    And the session is at 101870 input tokens
    Then the "Context" section shows "🧠 ███▓▓░░░░" in yellow

  Scenario: A compact in the log sets the base to the first request after it
    Given CLAUDE_CODE_AUTO_COMPACT_WINDOW is 200000
    And the session log has a request of 65130 tokens
    And the session log has a compact
    And the session log has a request of 20000 tokens
    And the session is at 72256 input tokens
    Then the "Context" section shows "🧠 █▓▓▓░░░░░" in yellow

  Scenario: A base at full cells still shows a shaded cell when the context grows
    Given CLAUDE_CODE_AUTO_COMPACT_WINDOW is 200000
    And the session log has a request of 161990 tokens
    And the session is at 167000 input tokens
    Then the "Context" section shows "🧠 ████████▓" in red

  Scenario: A sidechain request first is not the base
    Given CLAUDE_CODE_AUTO_COMPACT_WINDOW is 200000
    And the session log has a sidechain request of 150000 tokens
    And the session log has a request of 65130 tokens
    And the session is at 72256 input tokens
    Then the "Context" section shows "🧠 ████▓░░░░" in yellow

  Scenario: Without the compact window the base is the share of the context window
    Given CLAUDE_CODE_AUTO_COMPACT_WINDOW is not set
    And the session log has a request of 65130 tokens
    And the session has a context window of 200000 tokens
    And the session is at 72256 input tokens
    And 43% context usage
    Then the "Context" section shows "🧠 ███▓░░░░░" in yellow

  Scenario Outline: Models section
    Given the <active> model
    And <🐸> haiku at $1, <🎸> sonnet at $3, <🎭> opus at 5$ requests
    Then the "Models" section shows "<icons>" in <color>

    Examples:
      | active | 🐸  | 🎸 | 🎭 | icons       | color | #                |
      | opus   | 0   | 0  | 42 | [🎭¹⁰]        | green | all opus         |
      | opus   | 50  | 0  | 10 | 🐸⁸[🎭²]      | green | 5x haiku         |
      | sonnet | 10  | 10 | 10 | 🐸⁴[🎸³]🎭³   | green | all models equal |
      | haiku  | 100 | 0  | 0  | [🐸¹⁰]        | green | all haiku        |

  Scenario: Enterprise shows only the current model
    Given the opus model
    Then the "Models" section shows "🎭"

  Scenario: Subscription shows the account mark after the models
    Given the "account" piece is on
    And the opus model
    And 0 haiku at $1, 0 sonnet at $3, 42 opus at 5$ requests
    And the account marks are
      | ham@              | 🐹 |
      | mus@              | 🐭 |
      | bear@example.test | 🐰 |
    And the account is "ham@example.test"
    Then the "🐹" mark comes right after the "Models" section

  Scenario: Enterprise shows the account mark after the models
    Given the "account" piece is on
    And the opus model
    And the account marks are
      | ham@              | 🐹 |
      | mus@              | 🐭 |
      | bear@example.test | 🐰 |
    And the account is "bear@example.test" of type "claude_enterprise"
    Then the "🐰" mark comes right after the "Models" section

  Scenario: Subscription shows the mark of another account
    Given the "account" piece is on
    And the opus model
    And 0 haiku at $1, 0 sonnet at $3, 42 opus at 5$ requests
    And the account marks are
      | ham@              | 🐹 |
      | mus@              | 🐭 |
      | bear@example.test | 🐰 |
    And the account is "mus@example.test"
    Then the "🐭" mark comes right after the "Models" section

  Scenario: Switching the account changes the mark
    Given the "account" piece is on
    And the opus model
    And 0 haiku at $1, 0 sonnet at $3, 42 opus at 5$ requests
    And the account marks are
      | ham@              | 🐹 |
      | mus@              | 🐭 |
      | bear@example.test | 🐰 |
    And the account is "ham@example.test"
    Then the "🐹" mark comes right after the "Models" section
    When the account is "mus@example.test"
    Then the "🐭" mark comes right after the "Models" section
    And the status line has no "🐹"

  Scenario Outline: No mark when no account matches
    Given the "account" piece is on
    And the opus model
    And 0 haiku at $1, 0 sonnet at $3, 42 opus at 5$ requests
    And the account marks are
      | ham@              | 🐹 |
      | mus@              | 🐭 |
      | bear@example.test | 🐰 |
    And the account is "<email>"
    Then the line is the same as with no account

    Examples:
      | email            |
      | zed@example.test |

  Scenario: No mark without a map file
    Given the "account" piece is on
    And the opus model
    And 0 haiku at $1, 0 sonnet at $3, 42 opus at 5$ requests
    And the account is "ham@example.test"
    Then the line is the same as with no account

  Scenario Outline: The enterprise bars take the usage reply limit
    Given a fake token for the usage reply
    And the usage reply has a spend of 50.0 and a monthly limit of <limit>
    And the day started with 40.0 of the month spent
    Then the status line shows "<sun>"
    And the status line shows "<moon>"

    Examples: the limit is in cents
      | limit | sun          | moon         |
      | 25000 | 🌞 ████░░░░░ | 🌛 ██░░░░░░░ |
      | none  | 🌞 $10.00    | 🌛 $50.00    |
      | null  | 🌞 $10.00    | 🌛 $50.00    |
      | 0     | 🌞 $10.00    | 🌛 $50.00    |

  Scenario: A failed usage call with no good value shows no spend bars
    Given a fake token for the usage reply
    And the usage call fails
    Then the status line has no "🌞"
    And the status line has no "🌛"

  Scenario: A failed usage call keeps the last good spend
    Given a fake token for the usage reply
    And the last good usage was a spend of 50.0 and a monthly limit of 250.0
    And the usage call fails
    And the day started with 40.0 of the month spent
    Then the status line shows "🌞 ████░░░░░"
    And the status line shows "🌛 ██░░░░░░░"

  Scenario: The brain uses the compact window from the environment
    Given CLAUDE_CODE_AUTO_COMPACT_WINDOW is 200000
    And a 1M session with 83500 input tokens at 99% used
    Then the "Context" section shows "🧠 █████░░░░" in yellow

  Scenario: The brain uses used_percentage without the compact window
    Given CLAUDE_CODE_AUTO_COMPACT_WINDOW is not set
    And a 1M session with 100000 input tokens at 12% used
    Then the "Context" section shows "🧠 █░░░░░░░░" in green

  Scenario: A failed first call of the day shows bars on the next good call
    Given a fake token for the usage reply
    And the usage reply has a spend of 50.0 and a monthly limit of 25000
    And the usage call fails
    Then the status line has no "🌛"
    Given the last failed usage call was 400 seconds ago
    And the usage call works
    Then the status line shows "🌛 ██░░░░░░░"

  Scenario: The saved base is kept when the log changes before it
    Given CLAUDE_CODE_AUTO_COMPACT_WINDOW is 200000
    And the session log has a request of 65130 tokens
    And the session is at 65130 input tokens
    Then the "Context" section shows "🧠 ████░░░░░" in yellow
    Given the first request in the session log is 20000 tokens
    And the session log has a request of 72256 tokens
    And the session is at 72256 input tokens
    Then the "Context" section shows "🧠 ████▓░░░░" in yellow

  Scenario: Before the first request after a compact the base is the lowest seen
    Given CLAUDE_CODE_AUTO_COMPACT_WINDOW is 200000
    And the session log has a request of 65130 tokens
    And the session log has a compact
    And the session is at 41750 input tokens
    Then the "Context" section shows "🧠 ██░░░░░░░" in green
    Given the session is at 71810 input tokens
    Then the "Context" section shows "🧠 ██▓▓░░░░░" in yellow

  Scenario: A compact between two ticks resets the base
    Given CLAUDE_CODE_AUTO_COMPACT_WINDOW is 200000
    And the session log has a request of 65130 tokens
    And the session is at 65130 input tokens
    Then the "Context" section shows "🧠 ████░░░░░" in yellow
    Given the session log has a compact
    And the session log has a request of 20000 tokens
    And the session is at 100200 input tokens
    Then the "Context" section shows "🧠 █▓▓▓▓░░░░" in yellow

  Scenario: A half request is counted once when it is complete
    Given CLAUDE_CODE_AUTO_COMPACT_WINDOW is 200000
    And the session log has a request of 65130 tokens
    And the session is at 65130 input tokens
    Then the "Context" section shows "🧠 ████░░░░░" in yellow
    Given the session log has a compact
    And the session log has a half request of 20000 tokens
    And the session is at 50100 input tokens
    Then the "Context" section shows "🧠 ███░░░░░░" in green
    Given the half request is completed
    And the session is at 100200 input tokens
    Then the "Context" section shows "🧠 █▓▓▓▓░░░░" in yellow
