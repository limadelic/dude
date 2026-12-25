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
