@roster:empty
Feature: A verb with no name says it needs one

  @roster:sent
  Scenario Outline: A verb with no name means dude
    * > dude <sentence>
      | no dude named dude |
    Examples:
      | sentence     |
      | on           |
      | off          |
      | rm           |
      | -rm          |
      | color        |
      | color orange |
      | mv walter    |

  Scenario: Mv with no word needs a name
    * > dude mv
      | mv needs a name |

  Scenario: Loose words with no dude say to start with yolo
    * > dude hi there
      """
      no dudes yet, start with: dude yolo
      """

  Scenario Outline: Loose words show the usage
    * > dude <words>
      | Usage: dude FILTERS [COMMAND] |
    Examples:
      | words     |
      | new solo  |
      | new color |
