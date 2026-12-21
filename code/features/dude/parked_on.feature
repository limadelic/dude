@roster:parked
Feature: On brings back a live silo that the roster does not know

  Scenario: On resumes a parked silo that has no roster entry
    * > dude silo wick off
      | off: wick |
      | exit 0 |
    * > dude silo wick on
      | on: wick |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b30 |
      | rm 7f1a2b30 |
      | --bg --name wick --resume 7f1a2b20-2000-4000-8000-000000002030 |
