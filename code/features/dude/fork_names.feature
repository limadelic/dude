@roster:painted
Feature: A star finds a fork by its own name after the word forks

  Scenario: After forks, a name with a star finds the fork by its own name
    * > dude forks t*
      | plum.finch ⑂ tern |
      | (egret) |

  Scenario: After forks, a minus and a star take the fork out by its own name
    * > dude forks -t*
      | fig.finch ⑂ egret |
      | (tern) |

  Scenario: After forks, a name with a star still finds the whole name
    * > dude forks plum*
      | plum.finch ⑂ tern |
      | (egret) |

  Scenario: Without the word forks, a star does not look at the fork name
    * > dude silos t*
      | (tern) |
