@roster:none
Feature: No dudes

  Rule: With no dude at all, a command says to start with yolo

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
        | plan hall    |
        | eli local    |

  Rule: With the yes, on says to make a dude

    @settings:yes
    Scenario: On with no dude and the yes says to make one
      * > dude on
        | no dudes yet, make one with: dude new |
