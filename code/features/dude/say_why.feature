@roster:switched
Feature: On says why a dude cannot start

  Scenario: A stopped job whose folder is gone is not resumed
    Given the claude job "7f1a2b31" named "quail" with session "7f1a2b31-2000-4000-8000-000000002031" is off
    And the claude job "7f1a2b31" runs in the folder "/no/such/folder"
    * > dude silo quail on
      | failed: quail: no folder /no/such/folder |
      | exit 1 |
    * no claude call was made

  Scenario: A parked silo whose folder is gone stays in off.json
    Given the parked silo "moss" in folder "/no/such/folder" with id "7f1a2b33-2000-4000-8000-000000002033"
    And the transcript of session "7f1a2b33-2000-4000-8000-000000002033" exists
    * > dude silo moss on
      | failed: moss: no folder /no/such/folder |
      | exit 1 |
    * the off.json has the silo "moss"
    * no claude call was made

  Scenario: A parked silo with no transcript is not resumed
    Given the parked silo "newt" in folder "/tmp" with id "7f1a2b32-2000-4000-8000-000000002032"
    * > dude silo newt on
      | failed: newt: no transcript 7f1a2b32-2000-4000-8000-000000002032 |
      | exit 1 |
    * the off.json has the silo "newt"
    * no claude call was made
