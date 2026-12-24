@roster:twins
Feature: Two live sessions with one name take nothing

  Scenario: Rm of a name that two live sessions have is refused
    * > dude rm dude
      | failed: more than one dude named dude |
      | exit 1 |
    * no claude call was made

  Scenario: Off of a name that two live sessions have is refused
    * > dude off dude
      | failed: more than one dude named dude |
      | exit 1 |
    * no claude call was made
