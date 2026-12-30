@roster:sent
Feature: A command word with one word it does not know prints its help line

  Scenario Outline: A command word with one unknown word after dew prints its help line, for <line>
    * > dude <line>
      """
      <out>
      """

    Examples:
      | line             | out                                                                                                    |
      | dew eli rules    | dude eli [global\|local]  # Check a rules file for faults, by line                                     |
      | dew eli nonsense | dude eli [global\|local]  # Check a rules file for faults, by line                                     |
      | dew todo x       | dude [NAME] todo  # Print the todos of a dude                                                          |
      | dew off please   | dude [NAME] off  # Stop a dude and keep his session                                                    |
      | dew bar nope     | dude bar [PIECE...] [on\|off]  # Print the bar or pieces: brain, pomo, sun, moon, models, account; on and off switch it |
      | dew hooks please | dude hooks [on\|off]  # Put the dude hooks in or out of settings.json                                  |

  Scenario Outline: More than one word after a command word is sent to dew, for <line>
    * > dude <line>
      """
      “<text>” → sent to dew
      """

    Examples:
      | line                   | text                |
      | dew donny of           | donny of            |
