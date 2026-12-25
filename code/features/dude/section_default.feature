@roster:plain
Feature: A section word with no name means dude in a plain shell

  Scenario Outline: A section of dude prints with no session and no claude
    * > dude <word>
    * the screen shows
      """
      dude
      <line>
      """
    Examples:
      | word  | line             |
      | plans | - plan the night |
      | todos | no todos         |
      | riley | no riley         |
