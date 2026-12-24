@roster:named
Feature: Mv takes a move only with a new name

  Scenario: Mv with two words that are no move changes nothing
    * > dude kiwi mv new name
      | exit 1 |
    * > dude dom plum
      | kiwi |

  Scenario: Mv with nothing after it changes nothing
    * > dude kiwi mv
      | exit 1 |
    * > dude dom plum
      | kiwi |

  Scenario: Mv with a name that is taken changes nothing
    * > dude kiwi mv lime.birch
      | exit 1 |
    * > dude dom plum
      | kiwi |
    * > dude dom oak
      | lime.birch |

  Scenario: Mv of a name to itself changes nothing
    * > dude kiwi mv kiwi
      | exit 1 |
    * > dude dom plum
      | kiwi |
