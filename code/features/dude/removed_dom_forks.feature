@roster:forkdoms
Feature: A removed dom strikes its forks in the lists

  Scenario: A removed dom strikes its forks in the lists
    * > dude dom fig rm
      | exit 0 |
    * > dude doms
      | exit 0 |
      | ~🔴 fig |
      | ~└─ feat |
    * > dude dom fig -rm
      | exit 0 |
    * > dude doms
      | exit 0 |
    * the screen shows
      """
      🔴 fig  0
      └─ feat 0
      """
