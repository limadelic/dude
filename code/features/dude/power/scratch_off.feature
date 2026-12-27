@roster:switched @jobs:otter_tmp
Feature: Off keeps the tmp folder of a job, and on gives it back

  Scenario: Off moves the tmp files out, and on gives them back
    * > dude otter off
      | off: otter |
    * > ls $DUDE_SCRATCH/7f1a2b20
      | draft.md |
      | notes.txt |
    * > dude otter on
      | on: otter |
    * > ls ~/.claude/jobs/7f1a2b20/tmp
      | draft.md |
      | notes.txt |

  Scenario: Rm moves the tmp files out, and -rm gives them back
    * > dude otter rm
      | removed: otter |
    * > ls $DUDE_SCRATCH/7f1a2b20
      | draft.md |
      | notes.txt |
    * > dude otter -rm
      | back: otter |
    * > ls ~/.claude/jobs/7f1a2b20/tmp
      | draft.md |
      | notes.txt |

  Scenario: On starts a dude whose tmp files are gone
    * > dude otter off
      | off: otter |
    * > mv $DUDE_SCRATCH ~/gone
    * > dude otter on
      | on: otter |
