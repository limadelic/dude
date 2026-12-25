@roster:forkdoms
Feature: A removed dom strikes its forks in the lists

  Scenario: A removed dom strikes its forks in the lists
    * > dude dom fig rm
    * > dude doms
      | ~🔴 fig |
      | ~└─ feat |
    * > dude dom fig -rm
    * > dude doms
    * the screen shows
      """
      🔴 fig  0
      └─ feat 0
      """
