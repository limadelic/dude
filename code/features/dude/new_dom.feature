@roster:finches
Feature: New makes a dom

  Scenario: New makes the folder a dom and shows it
    * in the folder "zulu"
    * > dude new dom zulu 🦓
      | made: 🦓 zulu |
      | exit 0 |
    * > dude doms
      | 🦓 zulu | 0 |

  Scenario: A new silo can go in the new dom at once
    * in the folder "zulu"
    * > dude new dom zulu 🦓
    * > dude new solo robin dom zulu
      | made: robin |
      | exit 0 |
    * > dude dom zulu solos
      | robin |

  Scenario: New makes the dom when the dude folder is not there
    * the dude folder is not there
    * in the folder "zulu"
    * > dude new dom zulu 🦓
      | made: 🦓 zulu |
      | exit 0 |
    * > dude doms
      | 🦓 zulu | 0 |

  Scenario: A dom that is there fails and does not change
    * in the folder "zulu"
    * > dude new dom plum 🦓
      | failed: plum is there already |
      | exit 1 |
    * > dude doms
      | 🎳 plum | 3 |
    * > dude doms
      | (🦓) |
