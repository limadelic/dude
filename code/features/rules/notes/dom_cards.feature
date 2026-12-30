@roster:roled
Feature: Dude dom cards prints the open cards of a dom

  Scenario: A name that is no dom has no cards to print
    * > dude dom gecko cards
      """
      unknown dom: gecko
      """
