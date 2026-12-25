@roster:named
Feature: Mv takes a move only with a new name

  Scenario: Mv with two words that are no move changes nothing
    * > dude kiwi mv new name
    * > dude dom plum
      | ~kiwi |

  Scenario: Mv with nothing after it changes nothing
    * > dude kiwi mv
    * > dude dom plum
      | ~kiwi |

  Scenario: Mv of a name to itself changes nothing
    * > dude kiwi mv kiwi
    * > dude dom plum
      | ~kiwi |

  Scenario Outline: Mv to a bad new name changes nothing
    * > dude <sentence>
    * > dude dom plum
      | ~kiwi |

    Examples:
      | sentence            |
      | kiwi mv rob-in      |
      | kiwi mv robin*      |
      | kiwi mv core        |
      | kiwi mv off         |
      | kiwi mv -rm         |
