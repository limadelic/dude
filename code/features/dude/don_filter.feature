@roster:donnagged
Feature: Dude don filter

  Scenario: A don filter keeps the don that has a nag and drops the other nags
    * > dude nags don bay
      | 1 | bay.reed |
      | (🌊) | |
      | (moss.pike) | |

  Scenario: A don filter comes after the nags word
    * > dude don bay nags
      | 1 | bay.reed |
      | (🌊) | |
      | (moss.pike) | |

  Scenario: A don with no nag shows no nag
    * > dude nags don moss
      | (bay.reed) | |
      | (moss.pike) | |

  Scenario: An unknown dom in the chain is an error
    * > dude nags don nobody
      | unknown dom: nobody |
