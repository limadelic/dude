@roster:sent
Feature: A command word after a dude's name is never sent to the dude as a message

  Scenario Outline: A bare command word after dew is refused, not sent, for <line>
    * > dude <line>
      | <out> |
      | exit 1 |
    * no dude got a message

    Examples:
      | line      | out                 |
      | dew help  | help takes no name  |
      | dew tree  | tree takes no name  |
      | dew pub   | pub takes no name   |

  Scenario Outline: A command word that starts free text is still sent to dew, for <line>
    * > dude <line>
      | sent to dew |
      | exit 0 |
    * these dudes got a message
      | dew | <text> |

    Examples:
      | line                       | text                   |
      | dew help me with the tests | help me with the tests |
      | dew sort the cards by date | sort the cards by date |
      | dew off you go now         | off you go now         |
      | dew new plan for today     | new plan for today     |
      | dew bar is empty, look     | bar is empty, look     |
      | dew hooks                  | hooks                  |
      | dew tcr                    | tcr                    |
