@roster:guards
Feature: Cards are for the card dude

  Scenario: A minion of a dude that is not the card dude is refused the board, other gh commands go through
    * > dude minion < ~/issue.json
      | cards are for @moth, type dude moth WORDS |
    * > dude minion < ~/pr.json
