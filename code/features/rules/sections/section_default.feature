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
      | plans | 1  plan the night |
      | todos | no todos         |
      | riley | no riley         |

  @roster:none
  Scenario: A section word with no dude at all follows the folder like local
    * > dude todo
      | no local here or above, start one with: dude set KEY WORDS |
