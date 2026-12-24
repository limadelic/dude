@roster:switched
Feature: On finds a dude by its job, its session or its name before it resumes

  Scenario: A live job under a changed session id is on already
    Given the claude job "7f1a2b21" named "heron" with session "7f1a2b21-2000-4000-8000-000000002099" is live
    * > dude silo heron on
      | heron is on already |
      | exit 0 |
    * no claude call was made

  Scenario: A live job found by name only is on already
    Given the claude job "7f1a2b2d" named "jay ⑂ dusk" with session "7f1a2b2d-2000-4000-8000-000000002099" is live
    * > dude silo jay ⑂ dusk on
      | jay ⑂ dusk is on already |
      | exit 0 |
    * no claude call was made

  Scenario: A live dude with a row in off.json is on already
    Given the parked silo "heron" is in off.json with id "7f1a2b21-2000-4000-8000-000000002002"
    * the job "7f1a2b21" of session "7f1a2b21-2000-4000-8000-000000002002" has these keys
      | key  | value |
      | name | heron |
    * > dude silo heron on
      | heron is on already |
      | exit 0 |
    * no claude call was made
    * the off.json has no silo "heron"

  Scenario: An off job under a changed session id is respawned by its job id
    Given the claude job "7f1a2b23" named "wren" with session "7f1a2b23-2000-4000-8000-000000002099" is off
    * > dude silo wren on
      | on: wren |
      | exit 0 |
    * these claude calls were made
      | respawn 7f1a2b23 |

  Scenario: An old job with the same name does not beat the job id match
    Given the claude job "7f1a2b2e" named "wren" with session "7f1a2b2e-2000-4000-8000-000000002030" is off
    * > dude silo wren on
      | on: wren |
      | exit 0 |
    * these claude calls were made
      | respawn 7f1a2b23 |

  Scenario: An off job found by name only is respawned when it is the one row
    Given the claude job "7f1a2b2e" named "jay ⑂ dusk" with session "7f1a2b2e-2000-4000-8000-000000002030" is off
    * > dude silo jay ⑂ dusk on
      | on: jay ⑂ dusk |
      | exit 0 |
    * these claude calls were made
      | respawn 7f1a2b2e |

  Scenario: Two off jobs found by name only launch nothing
    Given the claude job "7f1a2b2e" named "jay ⑂ dusk" with session "7f1a2b2e-2000-4000-8000-000000002030" is off
    And the claude job "7f1a2b2f" named "jay ⑂ dusk" with session "7f1a2b2f-2000-4000-8000-000000002031" is off
    * > dude silo jay ⑂ dusk on
      | failed: jay ⑂ dusk: 2 sessions: 7f1a2b2e, 7f1a2b2f |
      | exit 1 |
    * no claude call was made
