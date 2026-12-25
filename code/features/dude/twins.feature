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

  Scenario: With a roster row, rm of a name that two live sessions have is refused
    Given the roster also has the dude "dude" in dom "plum" with id "7f1a2b70-3000-4000-8000-000000003070"
    * > dude rm dude
      | failed: more than one dude named dude |
      | exit 1 |
    * no claude call was made

  Scenario: With a roster row, off of a name that two live sessions have is refused
    Given the roster also has the dude "dude" in dom "plum" with id "7f1a2b70-3000-4000-8000-000000003070"
    * > dude dude off
      | failed: more than one dude named dude |
      | exit 1 |
    * no claude call was made

  Scenario: With a roster row, mv of a name that two live sessions have is refused
    Given the roster also has the dude "dude" in dom "plum" with id "7f1a2b70-3000-4000-8000-000000003070"
    And the dom "plum" is in the roster
    * > dude dude mv dom plum
      | failed: more than one dude named dude |
      | exit 1 |
    * no claude call was made

  Scenario: With a roster row, color of a name that two live sessions have is refused
    Given the roster also has the dude "dude" in dom "plum" with id "7f1a2b70-3000-4000-8000-000000003070"
    * > dude dude color green
      | failed: more than one dude named dude |
      | exit 1 |
    * no claude call was made
