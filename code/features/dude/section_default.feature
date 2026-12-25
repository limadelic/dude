@roster:plain
Feature: A section word with no name means dude in a plain shell

  Scenario Outline: A section of dude prints with no session and no claude
    Given the roster paths point into the home
    * > dude <word>
      | exit 0 |
    * the screen shows
      """
      dude

      <line>
      """
    * no claude call was made
    Examples:
      | word  | line             |
      | plans | - plan the night |
      | todos | no todos         |
      | riley | no riley         |
