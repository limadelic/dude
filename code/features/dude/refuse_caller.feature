@roster:whoami
Feature: A verb with no name acts on the caller's own silo

  Scenario Outline: Off and rm with no name need a name
    * I am lark ⑂ sprig
    * > dude <verb>
      | failed: <verb> needs a name |  |
      | exit 1 |  |
    * no claude call was made
    * no silo got a message
    Examples:
      | verb |
      | off  |
      | rm   |
