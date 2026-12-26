@roster:whoami
Feature: Yolo opens the agent view with no permission prompts

  @claude:echo
  Scenario: Yolo starts the agent view with the skip flag
    * > dude yolo
      | --dangerously-skip-permissions |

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
