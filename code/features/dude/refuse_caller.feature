@roster:whoami
Feature: A verb with no name acts on the caller's own dude

  Scenario Outline: Off, rm and mv with no name need a name
    * I am lark ⑂ sprig
    * > dude <sentence>
      | failed: <verb> needs a name |

    Examples:
      | sentence  | verb |
      | off       | off  |
      | rm        | rm   |
      | mv walter | mv   |

  Scenario: On with no name acts on the dude named dude in a session
    * I am lark ⑂ sprig
    * > dude on
      | no dude named dude |
