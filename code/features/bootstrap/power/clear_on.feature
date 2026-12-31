@roster:clearoff
Feature: On after a clear resumes the session of now

  Scenario: On of a dude with no live row resumes the session of its job
    The old session of lark is 7d3e9a10-4000-4000-8000-000000000001, the job state sessionId before the clear.
    The new session of lark is 7d3e9a10-4000-4000-8000-000000000002, the resumeSessionId of the same job state.
    * > dude lark on
      | on: lark |
    * > cat ~/.claude/launches
      | --resume 7d3e9a10-4000-4000-8000-000000000002 |
