@roster:empty
Feature: A verb with no name says it needs one, and makes nothing

  Scenario Outline: A verb with no name in the shell acts on the dude named dude, and says so when there is none
    * > dude <sentence>
      | no dude named dude |  |
      | exit 1 |  |
    * no claude call was made
    Examples:
      | sentence     |
      | on           |
      | off          |
      | rm           |
      | -rm          |
      | color        |
      | color orange |
      | mv walter    |

  Scenario: Mv with no word needs a name and moves nothing
    * > dude mv
      | failed: mv needs a name |  |
      | exit 1 |  |
    * no claude call was made

  Scenario Outline: Words with no set and no command show the usage, not set too wide
    * > dude <words>
      | Usage: dude FILTERS [COMMAND] |  |
      | exit 1 |  |
    * no claude call was made
    Examples:
      | words       |
      | hi there    |
      | new solo    |
      | new color   |
