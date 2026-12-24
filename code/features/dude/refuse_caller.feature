@roster:whoami
Feature: A verb with no name acts on the caller's own silo

  Scenario Outline: Off, rm and mv with no name need a name
    * I am lark ⑂ sprig
    * > dude <sentence>
      | failed: <verb> needs a name |  |
      | exit 1 |  |
    * no claude call was made
    * no silo got a message
    Examples:
      | sentence  | verb |
      | off       | off  |
      | rm        | rm   |
      | mv walter | mv   |

  Scenario Outline: On and -rm with no name act on the dude named dude in a session
    * I am lark ⑂ sprig
    * > dude <sentence>
      | no dude named dude |  |
      | exit 1 |  |
    * no claude call was made
    Examples:
      | sentence |
      | on       |
      | -rm      |
