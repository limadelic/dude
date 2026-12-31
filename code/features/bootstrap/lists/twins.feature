@roster:twins
Feature: Two live sessions with one name take nothing

  Scenario: Rm of a name that two live sessions have is refused
    * > dude rm dude
      | more than one dude named dude |

  Scenario: Off of a name that two live sessions have is refused
    * > dude off
      | more than one dude named dude |

  Scenario: Color of a name that two live sessions have is refused
    * > dude color green
      | more than one dude named dude |
