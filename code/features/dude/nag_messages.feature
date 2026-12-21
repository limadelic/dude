@roster:pending
Feature: Words after nags are a message to the nagging silos

  Scenario: Nags get the words and the idle silo does not
    * > dude nags hi there
      | nags: hi there |
      | sent to ash.wren |
      | sent to bay.reed |
      | exit 0 |
    * these silos got a message
      | ash.wren | hi there |
      | bay.reed | hi there |
