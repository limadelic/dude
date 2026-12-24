@roster:finches
Feature: Book index prints the parts, chapters and topics of the book

  Scenario: The book index prints each title of the index, plain
    * > dude book index
      | exit 0 |
    * the output has no escape code
    * the screen has the titles of the book index in order

  Scenario: Another book sentence does what it did before
    * > dude book on
      | no dude named book |
      | exit 1 |
