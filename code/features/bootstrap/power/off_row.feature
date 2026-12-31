@roster:offrow
Feature: Off of a dude the daemon no longer lists takes its job folder out

  Scenario: Off by dom takes the job folder out of the jobs folder
    * > dude dom plum off
      | wren is off already |
    * > ls ~/.claude/jobs
      | 7e7e7e7f |
    * > ls $DUDE_SCRATCH
      | 7e7e7e7e.job |

  Scenario: Off of an ended fork takes its job folder out
    * > dude fork moss off
      | wren ⑂ moss is off already |
    * > ls ~/.claude/jobs
      | 7e7e7e7e |
    * > ls $DUDE_SCRATCH
      | 7e7e7e7f.job |

  Scenario: On brings back a dude whose job folder was taken out
    * > dude dom plum off
      | wren is off already |
    * > dude wren on
      | on: wren |

  @roster:clearoff
  Scenario: Off of a cleared dude parks the session that resumes
    The old session of lark is 7d3e9a10-4000-4000-8000-000000000001, the job state sessionId before the clear.
    The new session of lark is 7d3e9a10-4000-4000-8000-000000000002, the resumeSessionId of the same job state.
    * > dude lark off
      | lark is off already |
    * > dude lark on
      | on: lark |
    * > cat ~/.claude/launches
      | --resume 7d3e9a10-4000-4000-8000-000000000002 |
