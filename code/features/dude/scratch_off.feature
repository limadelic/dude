@roster:switched
Feature: Off keeps the tmp folder of a job, and on gives it back

  Scenario: Off then on gives the tmp files back
    Given the job "7f1a2b20" of session "7f1a2b20-2000-4000-8000-000000002001" has these keys
      | key | value |
      | cwd | /made/label  🎳 |
    And the job "7f1a2b20" has these tmp files
      | notes.txt |
      | draft.md |
    * > dude otter off
      | off: otter |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b20 |
      | rm 7f1a2b20 |
    * the off folder "7f1a2b20" has these tmp files
      | draft.md |
      | notes.txt |
    * > dude otter on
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
    * > dude otter off
      | failed: otter |
      | exit 1 |
    * these claude calls were made
      | stop 7f1a2b20 |
    * the job "7f1a2b20" now has these tmp files
      | notes.txt |
    * the off.json has the dude "otter"

  Scenario: Claude rm fails, then on gives the tmp files back to the same job
    Given the job "7f1a2b20" of session "7f1a2b20-2000-4000-8000-000000002001" has these keys
      | key | value |
      | cwd | /made/label  🎳 |
    And the job "7f1a2b20" has these tmp files
      | notes.txt |
    And the claude rm fails
    * > dude otter off
      | failed: otter |
      | exit 1 |
    * the off folder "7f1a2b20" has these tmp files
      | notes.txt |
    * > dude otter on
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
    * > dude otter off
      | off: otter |
      | exit 0 |
    * > dude otter mv lark
      | otter is lark now |
      | exit 0 |
    * > dude lark on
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
    * > dude otter rm
      | removed: otter |
      | exit 0 |
    * > dude otter -rm
      | back: otter |
      | exit 0 |
    * the job "1a2b3c4d" now has these tmp files
      | notes.txt |

  Scenario: A job with no tmp folder makes nothing in the off folder
    Given the job "7f1a2b20" of session "7f1a2b20-2000-4000-8000-000000002001" has these keys
      | key | value |
      | cwd | /made/label  🎳 |
    * > dude otter off
      | off: otter |
      | exit 0 |
    * the dude off folder is not there
    * > dude otter on
      | on: otter |
      | exit 0 |

  Scenario: A locked folder comes back with the rest of the tmp files
    Given the job "7f1a2b20" of session "7f1a2b20-2000-4000-8000-000000002001" has these keys
      | key | value |
      | cwd | /made/label  🎳 |
    And the job "7f1a2b20" has these tmp files
      | notes.txt |
      | draft.md |
    And the job "7f1a2b20" has a locked folder "vault"
    And the job "1a2b3c4d" has a tmp folder
    * > dude otter off
      | off: otter |
      | exit 0 |
    * > dude otter on
      | on: otter |
      | exit 0 |
    * the job "1a2b3c4d" now has these tmp files
      | draft.md |
      | notes.txt |
      | vault |
    * the locked folder "vault" of job "1a2b3c4d" is still locked
    * the off folder "7f1a2b20" is gone
    * the off.json has no dude "otter"

  Scenario: Files left in the off folder come back on the next on of a live dude
    Given the job "7f1a2b20" of session "7f1a2b20-2000-4000-8000-000000002001" has these keys
      | key | value |
      | cwd | /made/label  🎳 |
    And the job "7f1a2b20" has a tmp folder
    And the off folder "7f1a2b30" is left with these tmp files
      | notes.txt |
    And the parked dude "otter" with job "7f1a2b30" is in off.json
    * > dude otter on
    * the job "7f1a2b20" now has these tmp files
      | notes.txt |
    * the off folder "7f1a2b30" is gone
    * the off.json has no dude "otter"
