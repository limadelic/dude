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
    Given a context base of 10%
    And 90% context usage
    Then the "Context" section shows "🧠 █▓▓▓▓▓▓▓░" in red

  Scenario: Context bar grows from a base that was stale
    Given a context base of 98%
    And 38% context usage
    Then the "Context" section shows "🧠 ███░░░░░░" in yellow
    Given 61% context usage
    Then the "Context" section shows "🧠 ███▓▓░░░░" in yellow

  Scenario Outline: A new context drops the base of the session
    Given a context base of 10%
    And another session has a context base of 50%
    And 90% context usage
    When the session starts with source "<source>"
    Then the "Context" section shows "🧠 ████████░" in red
    And the base of the other session is still 50

    Examples:
      | source  |
      | compact |
      | clear   |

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
