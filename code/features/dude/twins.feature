@roster:twins
Feature: Two live sessions with one name take nothing

  Scenario: Rm of a name that two live sessions have is refused
    * > dude rm dude
      | failed: more than one dude named dude |

  Scenario: Off of a name that two live sessions have is refused
    * > dude dude off
      | failed: more than one dude named dude |

  Scenario: Color of a name that two live sessions have is refused
    * > dude dude color green
      | failed: more than one dude named dude |
