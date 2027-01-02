@roster:clearing
Feature: A cleared dude moves with the log of the session of now

  Scenario: A cleared dude moves with the log of the session after its clear
    The old session of lark is 7d3e9a10-4000-4000-8000-000000000001, the sessionId of its job state before the clear.
    The new session of lark is 7d3e9a10-4000-4000-8000-000000000002, the resumeSessionId of the same job state; its log is the file in projects/fig with the text after clear.
    The job folder 7d3e9a10 is the job of lark.
    * > ls ~/.claude/projects/fig
      """
      7d3e9a10-4000-4000-8000-000000000002.jsonl
      """
    * > dude lark mv plum
      | moved lark: ~/dom/fig  🔴 → ~/dom/plum  🎳 |
    * > cat ~/.claude/jobs/7d3e9a10/state.json
      | 7d3e9a10-4000-4000-8000-000000000002.jsonl |
    * > jq -r .message ~/.claude/projects/fig/7d3e9a10-4000-4000-8000-000000000002.jsonl
      """
      after clear
      """
