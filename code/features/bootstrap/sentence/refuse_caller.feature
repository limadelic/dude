@roster:whoami @dude:sprig
Feature: A verb with no name acts on the caller's own dude

  Scenario Outline: Rm and mv with no name need a name
    * > dude <sentence>
      | <verb> needs a name |

    Examples:
      | sentence  | verb |
      | rm        | rm   |
      | mv walter | mv   |

  Scenario: On with no name acts on the caller's own dude in a session
    * > dude on
      """
      lark ⑂ sprig is on already
      """
