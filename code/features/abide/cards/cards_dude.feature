Feature: A dude that does not own the cards (finch does not, robin does) cannot do card work

  @roster:cards @dude:finch
  Scenario: A dude that does not own the cards cannot send a minion to read the board
    * > Agent(gh project item-list 1 --owner acme, model haiku)
      | cards are for @robin, send it to them |

  @roster:cards @dude:finch
  Scenario: A dude that does not own the cards cannot send a minion to read the cards
    * > Agent(run gh issue list and gh issue view 7, model haiku)
      | cards are for @robin, send it to them |
