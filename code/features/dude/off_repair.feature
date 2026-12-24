@roster:switched
Feature: Off, rm and on take only the job of that dude

  Rule: A job of another name with the same id start is not the dude's job

    Scenario: Off of a dude does not stop a job of another name
      Given the roster also has the silo "wick" in dom "plum" with id "7f1a2b40-2000-4000-8000-000000002040"
      And the claude job "7f1a2b40" named "bee" with session "7f1a2b40-2000-4000-8000-000000003040" is live
      * > dude silo wick off
        | wick is off already |
        | exit 0 |
      * no claude call was made

    Scenario: Rm of a dude does not remove a job of another name
      Given the roster also has the silo "wick" in dom "plum" with id "7f1a2b40-2000-4000-8000-000000002040"
      And the claude job "7f1a2b40" named "bee" with session "7f1a2b40-2000-4000-8000-000000003040" is live
      * > dude silo wick rm
        | removed: wick |
        | exit 0 |
      * no claude call was made

    Scenario: On of a dude starts it, not the job of another name
      Given the roster also has the silo "wick" in dom "plum" with id "7f1a2b40-2000-4000-8000-000000002040"
      And the claude job "7f1a2b40" named "bee" with session "7f1a2b40-2000-4000-8000-000000003040" is live
      And the transcript of session "7f1a2b40-2000-4000-8000-000000002040" exists
      * > dude silo wick on
        | on: wick |
        | exit 0 |
      * these claude calls were made
        | --bg --resume 7f1a2b40-2000-4000-8000-000000002040 |

  Rule: A dude with two live jobs is refused, and the others still run

    Scenario: Off of a dude with two live jobs stops nothing
      Given the roster also has the silo "wick" in dom "plum" with id "7f1a2b40-2000-4000-8000-000000002040"
      And the claude job "7f1a2b40" named "wick" with session "7f1a2b40-2000-4000-8000-000000002040" is live
      And the claude job "7e7e7e7e" named "wick" with session "7e7e7e7e-2000-4000-8000-000000004040" is live
      * > dude silo wick silo otter off
        | failed: more than one dude named wick |
        | exit 1 |
      * no claude call was made

  Rule: A dude with a live job that has no session is found by its roster id

    Scenario: Off of a dude whose live job has no session stops that job
      Given the roster also has the silo "wick" in dom "plum" with id "7f1a2b40-2000-4000-8000-000000002040"
      And the claude job "7f1a2b40" named "wick" with no session is live
      * > dude silo wick off
        | off: wick |
        | exit 0 |
      * these claude calls were made
        | stop 7f1a2b40 |
        | rm 7f1a2b40 |

  Rule: A dude with no roster row is taken by its live job

    Scenario: Off of a dude with no roster row stops its live job, not a stopped one
      Given the claude job "7c7c7c7c" named "fin" with session "7c7c7c7c-2000-4000-8000-000000005001" is stopped
      And the claude job "7d7d7d7d" named "fin" with session "7d7d7d7d-2000-4000-8000-000000005002" is live
      * > dude silo fin off
        | off: fin |
        | exit 0 |
      * these claude calls were made
        | stop 7d7d7d7d |
        | rm 7d7d7d7d |

  Rule: The caller of a command goes last after a session change

    Scenario: Rm of the caller after /clear removes the other dude first
      Given the roster also has the silo "ash" in dom "plum" with id "7f1a2b40-2000-4000-8000-000000002040"
      And the job "7f1a2b40" of session "7f1a2b40-2000-4000-8000-000000002040" went on as "7f1a2b40-2000-4000-8000-000000002099" with flags
        | --add-dir | /plum/ash |
      And the claude job "7f1a2b40" named "ash" with session "7f1a2b40-2000-4000-8000-000000002099" is live
      And the roster also has the silo "moth" in dom "plum" with id "7e7e7e7e-2000-4000-8000-000000004040"
      And the claude job "7e7e7e7e" named "moth" with session "7e7e7e7e-2000-4000-8000-000000004040" is live
      And a session named "ash" with id "7f1a2b40-2000-4000-8000-000000002099"
      And I am ash
      * > dude silo ash silo moth rm
        | removed: moth |
        | removed: ash |
      * these claude calls were made
        | stop 7e7e7e7e |
        | rm 7e7e7e7e |
        | stop 7f1a2b40 |
        | rm 7f1a2b40 |
