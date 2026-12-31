Feature: A minion of finch cannot do card work (robin owns the cards)

  @roster:cards @dude:finch @minion
  Scenario: A minion of finch cannot read a card (robin owns the cards)
    * > gh issue view 7
      | cards are for @robin, send it to them |

  @roster:cards @dude:robin @minion
  Scenario: A minion of robin can name a card command (robin owns the cards)
    * > echo gh issue view 7
      | gh issue view 7 |
