Feature: Off keeps the tmp folder of a job, and on gives it back

  @roster:switched @jobs:otter_tmp
  Scenario: Off then on gives the tmp files back
    * > dude otter off
      | off: otter |
    * > dude otter on
      | on: otter |
    * > ls ~/.claude/jobs/7f1a2b20/tmp
      | draft.md |
      | notes.txt |
