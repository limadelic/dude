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

  Scenario: Yolo keeps a double dash in its args
    * > dude yolo x -- y
    * these claude calls were made
      | agents --dangerously-skip-permissions x -- y |
    * the exit is 0

  Scenario: Over ssh the keychain is unlocked once, before claude starts
    * the shell is over ssh
    * the keychain is not unlocked
    * > dude yolo
    * these claude calls were made
      | security unlock-keychain Library/Keychains/login.keychain-db |
      | agents --dangerously-skip-permissions |
    * the exit is 0

  Scenario: Without ssh the keychain is not unlocked
    * the shell is not over ssh
    * the keychain is not unlocked
    * > dude yolo
    * these claude calls were made
      | agents --dangerously-skip-permissions |
    * the exit is 0

  Scenario: An unlocked keychain is not unlocked again over ssh
    * the shell is over ssh
    * the keychain is unlocked
    * > dude yolo
    * these claude calls were made
      | agents --dangerously-skip-permissions |
    * the exit is 0

  Scenario: A claude that exits 1 does not stop yolo
    Given in the folder "work"
    * the claude exits 1
    * > dude yolo
    * these claude calls were made
      | agents --dangerously-skip-permissions |
    * the exit is 0

  Scenario: With no claude yolo says so and exits 127
    Given there is no claude
    * > dude yolo
      | command not found: claude |  |
      | exit 127 |  |

  Scenario: Help shows the yolo line
    * > dude help
      | yolo | Agent view with no permission prompts |
      | exit 0 |  |

  Scenario: A restart file runs only the restart run, without args
    Given in the folder "work"
    * the file "restart" is in the folder
    * > dude yolo --model opus
    * these claude calls were made
      | --dangerously-skip-permissions -c u have been restarted continue if needed |
    * the file "restart" is not in the folder
    * the exit is 0

  Scenario: A restart file left by the first run starts a second run, then it stops
    Given in the folder "work"
    * the claude leaves a restart file
    * > dude yolo
    * these claude calls were made
      | agents --dangerously-skip-permissions |
      | --dangerously-skip-permissions -c u have been restarted continue if needed |
    * the file "restart" is not in the folder
    * the exit is 0

  Scenario: The second run sees the value the first run put in the zshrc
    Given in the folder "work"
    * the claude leaves a restart file
    * the claude adds a value to the zshrc
    * > dude yolo
    * these claude calls were made
      | agents --dangerously-skip-permissions |
      | --dangerously-skip-permissions -c u have been restarted continue if needed |
      | mark from-first-run |
    * the exit is 0
