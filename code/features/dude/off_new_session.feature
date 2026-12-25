@roster:switched
Feature: Off, rm and on follow a dude that went on in a new session

  Scenario: Off stops a dude whose session changed, and parks its job
    Given the roster also has the silo "wick" in dom "plum" with id "7f1a2b40-2000-4000-8000-000000002040"
    And the job "7f1a2b40" of session "7f1a2b40-2000-4000-8000-000000002040" went on as "7f1a2b40-2000-4000-8000-000000002099" with flags
      | --add-dir | /plum/wick |
    And the claude job "7f1a2b40" named "wick" with session "7f1a2b40-2000-4000-8000-000000002099" is live
    And the job "7f1a2b40" has these tmp files
      | notes.txt |
    * > dude silo wick off
      | off: wick |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b40 |
      | rm 7f1a2b40 |
    * the off.json has the silo "wick"
    * the off folder "7f1a2b40" has these tmp files
      | notes.txt |
    * > dude silo wick off
      | wick is off already |
      | exit 0 |

  Scenario: On after off brings back the new session with its flags
    Given the claude trusts every folder
    Given the roster also has the silo "wick" in dom "plum" with id "7f1a2b40-2000-4000-8000-000000002040"
    And the job "7f1a2b40" of session "7f1a2b40-2000-4000-8000-000000002040" went on as "7f1a2b40-2000-4000-8000-000000002099" with flags
      | --add-dir | /plum/wick |
    And the claude job "7f1a2b40" named "wick" with session "7f1a2b40-2000-4000-8000-000000002099" is live
    * > dude silo wick off
      | off: wick |
      | exit 0 |
    * > dude silo wick on
      | on: wick |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b40 |
      | rm 7f1a2b40 |
      | --bg --name wick --resume 7f1a2b40-2000-4000-8000-000000002099 --add-dir /plum/wick |

  Scenario: Rm of a dude whose session changed stops it and removes its job
    Given the roster also has the silo "wick" in dom "plum" with id "7f1a2b40-2000-4000-8000-000000002040"
    And the job "7f1a2b40" of session "7f1a2b40-2000-4000-8000-000000002040" went on as "7f1a2b40-2000-4000-8000-000000002099" with flags
      | --add-dir | /plum/wick |
    And the claude job "7f1a2b40" named "wick" with session "7f1a2b40-2000-4000-8000-000000002099" is live
    * > dude silo wick rm
      | removed: wick |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b40 |
      | rm 7f1a2b40 |
    * the off.json has the silo "wick"
