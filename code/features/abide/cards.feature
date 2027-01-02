Feature: Cards
  Only the card dude sends a minion to the cards: the issues and the board of the project on GitHub.

  Rule: Only the card dude sends a minion to the cards

    @roster:cards
    Scenario Outline: A dude that is not the card dude is refused <work>
      * > dude minion < ~/<input>
        | cards are for @robin, type dude robin WORDS |
      * > dude minion < ~/<goes on>

      Examples:
        | work              | input      | who                       | goes on   |
        | the board         | board.json | the card dude             | card.json |
        | the cards         | cards.json | the card dude             | card.json |
        | a card in a shell | peek.json  | a minion of the card dude | read.json |

  Rule: With no card dude, each dude sends a minion to the cards

    @roster:cardless
    Scenario: With no card dude, a minion reads a card and the board
      * > jq .cards ~/.claude/dude/settings.json
        """
        null
        """
      * > dude minion < ~/card.json
      * > dude minion < ~/board.json
