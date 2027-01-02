Feature: Yolo
  A dude is a long running session with one job.
  Dude yolo opens the agent view with no prompts, and with no dude at all each command says to start here.

  @roster:whoami
  Rule: Yolo opens the agent view with no prompts

    @claude:echo
    Scenario: Yolo starts the agent view with the skip flag
      * > dude yolo
        """
        agents --dangerously-skip-permissions
        """

  @roster:none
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

  @roster:none
  Rule: With the yes, on says to make a dude

    @settings:yes
    Scenario: On with no dude and the yes says to make one
      * > dude on
        | no dudes yet, make one with: dude new |

  @roster:whoami
  Rule: With no claude or with words yolo says so

    @claude:none
    Scenario: With no claude yolo says so
      * > dude yolo
        | command not found: claude |

    @claude:echo
    Scenario Outline: Yolo takes nothing after it, for <words>
      * > dude yolo <words>
        """
        Usage: dude FILTERS [COMMAND]
        """

      Examples:
        | words        |
        | opus         |
        | --model opus |
