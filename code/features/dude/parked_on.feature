@roster:switched
Feature: On brings back a parked silo that the roster does not know

  Scenario: On resumes a parked silo that has no roster entry
    Given the claude trusts every folder
    Given the parked silo "wick" is in off.json with id "7f1a2b30-2000-4000-8000-000000002030"
    * > dude silo wick on
      | on: wick |
      | exit 0 |
    * these claude calls were made
      | --bg --name wick --resume 7f1a2b30-2000-4000-8000-000000002030 |

  Scenario: A parked silo shows in its silo view
    Given the parked silo "wick" is in off.json with id "7f1a2b30-2000-4000-8000-000000002030"
    * > dude silo wick
      | ok state: off |
      | exit 1 |
