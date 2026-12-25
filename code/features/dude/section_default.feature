@roster:plain
Feature: A section word with no name means dude

  Scenario Outline: A section of dude prints
    * > dude <word>
      """
      dude
      <line>
      """
    Examples:
      | word  | line             |
      | plans | - plan the night |
      | todos | no todos         |
      | riley | no riley         |
