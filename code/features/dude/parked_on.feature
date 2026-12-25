@roster:switched
Feature: On brings back a parked dude that the roster does not know

  Scenario: On resumes a parked dude that has no roster entry
    Given the claude trusts every folder
    Given the parked dude "wick" is in off.json with id "7f1a2b30-2000-4000-8000-000000002030"
    * > dude wick on
      | on: wick |
      | exit 0 |
    * these claude calls were made
      | --bg --name wick --resume 7f1a2b30-2000-4000-8000-000000002030 |

  Scenario: A parked dude shows in its view
    Given the parked dude "wick" is in off.json with id "7f1a2b30-2000-4000-8000-000000002030"
    * > dude wick
      | ok state: off |
      | exit 1 |
