@roster:named
Feature: Mv takes a move only with a new name

  Scenario: Mv with two words that are no move changes nothing
    * > dude kiwi mv new name
      """
      Usage: dude FILTERS [COMMAND]
      """
    * > dude dom plum
      | ~kiwi |

  Scenario: Mv with nothing after it changes nothing
    * > dude kiwi mv
      """
      Usage: dude FILTERS [COMMAND]
      """
    * > dude dom plum
      | ~kiwi |

  Scenario: Mv of a name to itself changes nothing
    * > dude kiwi mv kiwi
      """
      failed: kiwi is there already
      """
    * > dude dom plum
      | ~kiwi |

  Scenario Outline: Mv to a bad new name changes nothing
    * > dude <sentence>
      """
      <output>
      """
    * > dude dom plum
      | ~kiwi |

    Examples:
      | sentence       | output                               |
      | kiwi mv rob-in | Usage: dude FILTERS [COMMAND]        |
      | kiwi mv robin* | Usage: dude FILTERS [COMMAND]        |
      | kiwi mv core   | failed: core is a command, use @core |
      | kiwi mv off    | failed: off is a command, use @off   |
      | kiwi mv -rm    | Usage: dude FILTERS [COMMAND]        |
