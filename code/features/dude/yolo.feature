@roster:whoami
Feature: Yolo opens the agent view with no permission prompts

  Scenario: Yolo calls agents with the skip flag
    * > dude yolo
    * these claude calls were made
      | agents --dangerously-skip-permissions |
    * the exit is 0

  Scenario: Yolo passes its args on to agents
    * > dude yolo --model opus
    * these claude calls were made
      | agents --dangerously-skip-permissions --model opus |
    * the exit is 0

  Scenario: Help shows the yolo line
    * > dude help
      | yolo | Agent view with no permission prompts |
      | exit 0 |  |
