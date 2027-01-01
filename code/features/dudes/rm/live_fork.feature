@roster:retired
Feature: Rm of a dude with a live fork

  Scenario: The dude is struck and its live fork stays live
    * > dude heron rm
      | removed: heron |
    * > dude dom plum
      | heron ⑂ dew |
      | heron ⑂ mist |

  Scenario: Rm of a live fork by its short name says it is on already
    * > dude dew -rm
      | heron ⑂ dew is on already |

  @roster:alone
  Scenario: -rm of a live dude says it is on already
    * > dude -rm
      | dude is on already |

  @roster:alone
  Scenario: -rm of a live dude by name says it is on already
    * > dude dude -rm
      | dude is on already |

  @roster:removedfork
  Scenario: -rm by a short name that two forks have asks for the full one
    * > dude dew -rm
      | more than one dude named dew: heron ⑂ dew, plum ⑂ dew |
    * > dude "plum ⑂ dew" -rm
      | back: plum ⑂ dew |
