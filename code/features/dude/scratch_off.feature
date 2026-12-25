@roster:switched
Feature: Off keeps the tmp folder of a job, and on gives it back

  Scenario: Off then on gives the tmp files back
    Given the job "7f1a2b20" of session "7f1a2b20-2000-4000-8000-000000002001" has these keys
      | key | value |
      | cwd | /made/label  🎳 |
    And the job "7f1a2b20" has these tmp files
      | notes.txt |
      | draft.md |
    * > dude silo otter off
      | off: otter |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b20 |
      | rm 7f1a2b20 |
    * the off folder "7f1a2b20" has these tmp files
      | draft.md |
      | notes.txt |
    * > dude silo otter on
      | on: otter |
      | exit 0 |
    * the job "1a2b3c4d" now has these tmp files
      | draft.md |
      | notes.txt |
    * the off folder "7f1a2b20" is gone

  Scenario: The move fails, the job is only stopped and the row stays
    Given the job "7f1a2b20" of session "7f1a2b20-2000-4000-8000-000000002001" has these keys
      | key | value |
      | cwd | /made/label  🎳 |
    And the job "7f1a2b20" has these tmp files
      | notes.txt |
    And the dude off folder is a file
    * > dude silo otter off
      | failed: otter |
      | exit 1 |
    * these claude calls were made
      | stop 7f1a2b20 |
    * the job "7f1a2b20" now has these tmp files
      | notes.txt |
    * the off.json has the silo "otter"

  Scenario: Claude rm fails, then on gives the tmp files back to the same job
    Given the job "7f1a2b20" of session "7f1a2b20-2000-4000-8000-000000002001" has these keys
      | key | value |
      | cwd | /made/label  🎳 |
    And the job "7f1a2b20" has these tmp files
      | notes.txt |
    And the claude rm fails
    * > dude silo otter off
      | failed: otter |
      | exit 1 |
    * the off folder "7f1a2b20" has these tmp files
      | notes.txt |
    * > dude silo otter on
      | on: otter |
      | exit 0 |
    * the job "7f1a2b20" now has these tmp files
      | notes.txt |
    * the off folder "7f1a2b20" is gone

  Scenario: Off, mv, then on gives the tmp files back to the new job
    Given the claude trusts every folder
    And the job "7f1a2b20" of session "7f1a2b20-2000-4000-8000-000000002001" has these keys
      | key | value |
      | cwd | /made/label  🎳 |
    And the claude job "7f1a2b20" runs in the folder "$HOME"
    And the job "7f1a2b20" has these tmp files
      | notes.txt |
    * > dude silo otter off
      | off: otter |
      | exit 0 |
    * > dude silo otter mv lark
      | otter is lark now |
      | exit 0 |
    * > dude silo lark on
      | on: lark |
      | exit 0 |
    * the job "1a2b3c4d" now has these tmp files
      | notes.txt |

  Scenario: Rm then -rm gives the tmp files back
    Given the job "7f1a2b20" of session "7f1a2b20-2000-4000-8000-000000002001" has these keys
      | key | value |
      | cwd | /made/label  🎳 |
    And the job "7f1a2b20" has these tmp files
      | notes.txt |
    * > dude silo otter rm
      | removed: otter |
      | exit 0 |
    * > dude silo otter -rm
      | back: otter |
      | exit 0 |
    * the job "1a2b3c4d" now has these tmp files
      | notes.txt |

  Scenario: A job with no tmp folder makes nothing in the off folder
    Given the job "7f1a2b20" of session "7f1a2b20-2000-4000-8000-000000002001" has these keys
      | key | value |
      | cwd | /made/label  🎳 |
    * > dude silo otter off
      | off: otter |
      | exit 0 |
    * the dude off folder is not there
    * > dude silo otter on
      | on: otter |
      | exit 0 |
