Feature: A dude can send a minion to read a card when it owns the cards or nobody does

  @roster:cards @dude:robin
  Scenario: A dude that owns the cards (robin owns them) can send a minion to read a card
    * > Agent(gh issue view 7, model haiku)
      | allowed |

  @roster:cardless @dude:finch
  Scenario: A dude in a home where nobody owns the cards can send a minion to read the board
    * > Agent(gh issue view 7, model haiku)
      | allowed |
    * > Agent(gh project item-list 1 --owner acme, model haiku)
      | allowed |
