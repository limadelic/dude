@roster:alone
Feature: The guide opens the book beside a terminal

  Scenario: With no net and no copy the guide does not open
    * > dude guide
      """
      The first start gets the book from the internet. Connect, then run dude guide again.
      """

  @roster:guided
  Scenario: With no net the guide opens the last copy
    * > dude guide
      | There is no internet connection, so this is your last saved copy of the book. |
      | The guide is open at http://127.0.0.1: |
      | Press Ctrl-C to close it. |
    * > cat ~/.claude/opened
      | http://127.0.0.1: |
