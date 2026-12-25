@roster:whoami
Feature: Yolo opens the agent view with no permission prompts

  Scenario: Yolo calls agents with the skip flag
    * > dude yolo
    * these claude calls were made
      | agents --dangerously-skip-permissions |

  Scenario: Yolo passes its args on to agents
    * > dude yolo --model opus
    * these claude calls were made
      | agents --dangerously-skip-permissions --model opus |

  Scenario: Yolo keeps a double dash in its args
    * > dude yolo x -- y
    * these claude calls were made
      | agents --dangerously-skip-permissions x -- y |

  Scenario: Over ssh the keychain is unlocked once, before claude starts
    * the shell is over ssh
    * the keychain is not unlocked
    * > dude yolo
    * these claude calls were made
      | security unlock-keychain Library/Keychains/login.keychain-db |
      | agents --dangerously-skip-permissions |

  Scenario: Without ssh the keychain is not unlocked
    * the shell is not over ssh
    * the keychain is not unlocked
    * > dude yolo
    * these claude calls were made
      | agents --dangerously-skip-permissions |

  Scenario: An unlocked keychain is not unlocked again over ssh
    * the shell is over ssh
    * the keychain is unlocked
    * > dude yolo
    * these claude calls were made
      | agents --dangerously-skip-permissions |

  Scenario: A claude that exits 1 does not stop yolo
    Given in the folder "work"
    * the claude exits 1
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

  Scenario: A restart file in the folder is not read, changed or deleted
    Given in the folder "work"
    * the file "restart" is in the folder
    * > dude yolo --model opus
    * these claude calls were made
      | agents --dangerously-skip-permissions --model opus |
    * the file "restart" is still in the folder

  Scenario: A restart file left by the first run starts a second run, then it stops
    Given in the folder "work"
    * the claude leaves a restart file
    * > dude yolo
    * these claude calls were made
      | agents --dangerously-skip-permissions |
      | --dangerously-skip-permissions -c u have been restarted continue if needed |
    * the file "restart" is not in the folder

  Scenario: The second run sees the value the first run put in the zshrc
    Given in the folder "work"
    * the claude leaves a restart file
    * the claude adds a value to the zshrc
    * > dude yolo
    * these claude calls were made
      | agents --dangerously-skip-permissions |
      | --dangerously-skip-permissions -c u have been restarted continue if needed |
      | mark from-first-run |
