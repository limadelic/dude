Feature: Who a dude can send a message to

  @roster:talk @dude:kid
  Scenario: Kid cannot send a message to sage, because only dew talks to sage
    * > SendMessage(to dune.sage, hi)
      | only dew talks to sage, send it to dew |

  @roster:talk @dude:dew
  Scenario: Dew can send a message to sage, because dew is the one who talks to sage
    * > SendMessage(to dune.sage, hi)
      | allowed |

  @roster:talk @dude:kid
  Scenario: Kid cannot send reed a message with no labels, because reed needs them
    * > SendMessage(to dune.reed, hi)
      | reed only does charts, with target:, steps: and expected: |
