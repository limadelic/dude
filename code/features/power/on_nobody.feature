@roster:none
Feature: With no dude at all, a command says to start or make one

  Scenario Outline: A command with no dude at all says to start with yolo
    * > dude <sentence>
      | no dudes yet, start with: dude yolo |

    Examples:
      | sentence     |
      | bar          |
      | color blue   |
      | off          |
      | mv walter    |
      | rm           |
      | on           |
      | cat          |
      | local        |
      | edit todo x  |
      | todo         |
      | plan hall    |
      | eli local    |

  @settings:yes
  Scenario: On with no dude and the yes says to make one
    * > dude on
      | no dudes yet, make one with: dude new |
