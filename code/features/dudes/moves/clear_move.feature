@roster:clearing
Feature: A cleared dude moves with the log of the session of now

  Scenario: A move into another dom links the log of the session of now
    * > dude lark mv plum
      | moved lark: ~/dom/fig  🔴 → ~/dom/plum  🎳 |
    * > cat ~/.claude/jobs/7d3e9a10/state.json
      | 7d3e9a10-4000-4000-8000-000000000002.jsonl |
    * > cat ~/.claude/projects/fig/7d3e9a10-4000-4000-8000-000000000002.jsonl
      """
      {"type":"user","message":"after clear"}
      """
