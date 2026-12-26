@roster:empty
Feature: A verb with no name says it needs one

  Scenario Outline: A verb with no name means dude
    * > dude <sentence>
      | failed: no dude named dude |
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
      | failed: mv needs a name |

  Scenario Outline: Loose words show the usage
    * > dude <words>
      | Usage: dude FILTERS [COMMAND] |
    Examples:
      | words       |
      | hi there    |
      | new solo    |
      | new color   |
