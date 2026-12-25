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
    * these claude calls were made
      | stop 7f1a2b20 |
      | rm 7f1a2b20 |
    * the off folder "7f1a2b20" has these tmp files
      | draft.md |
      | notes.txt |
    * > dude otter on
      | on: otter |
    * the job "1a2b3c4d" now has these tmp files
      | draft.md |
      | notes.txt |
    * the off folder "7f1a2b20" is gone
