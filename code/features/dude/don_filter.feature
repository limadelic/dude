@roster:donnagged
Feature: Dude don filter

  Scenario: A don filter keeps the don that has a nag and drops the other nags
    * > dude nags don bay
      | 🌊 | bay |
      | bay.reed | |
      | (moss.pike) | |
    * > dude nags don bay
      | exit 0 |

  Scenario: A don filter comes after the nags word
    * > dude don bay nags
      | 🌊 | bay |
      | bay.reed | |
      | (moss.pike) | |
    * > dude don bay nags
      | exit 0 |

  Scenario: A don with no nag shows no nag and exits 0
    * > dude nags don moss
      | (bay.reed) | |
      | (moss.pike) | |
    * > dude nags don moss
      | exit 0 |

  Scenario: An unknown dom in the chain is an error
    * > dude nags don nobody
      | unknown dom: nobody |
      | exit 1 |
