@roster:whoami
Feature: Yolo opens the agent view with no permission prompts

  Scenario: Yolo calls agents with the skip flag
    * > dude yolo
    * these claude calls were made
      | agents --dangerously-skip-permissions |

  Scenario: With no claude yolo says so and exits 127
    Given there is no claude
    * > dude yolo
      | command not found: claude |  |

  Scenario: Help shows the yolo line
    * > dude help
      | yolo | Agent view with no permission prompts |
