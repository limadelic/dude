@roster:switchjob
Feature: On finds a live dude by its job

  Scenario: A live job under a changed session id is on already
    * > dude heron on
      """
      heron is on already
      """

  Scenario: A live job found by name only is on already
    * > dude jay ⑂ dusk on
      """
      jay ⑂ dusk is on already
      """
