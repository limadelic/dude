Feature: Recap after a clear

  @roster:clearseat @hook:clear
  Scenario: After a clear the lark row takes the new session 7d3e9a10-4000-4000-8000-000000000002, not the old 0001
    * > dude recap
      """
      Your local: ~/fig/.claude/silos/lark/CLAUDE.local.md (missing, create it).
      """
    * > cat ~/.claude/dude/roster.json
      | lark |
      | 7d3e9a10-4000-4000-8000-000000000002 |

  @roster:clearseat @hook:ghost
  Scenario: After a clear of the unknown session 7d3e9a10-4000-4000-8000-000000000003 the lark row keeps 0001
    * > dude recap
      """
      Your local: ~/fig/CLAUDE.local.md.
      """
    * > cat ~/.claude/dude/roster.json
      | lark |
      | 7d3e9a10-4000-4000-8000-000000000001 |

  @roster:removedclear @hook:clearfork
  Scenario: After a clear, fork dude ⑂ feat of the removed dude gets the rules of dude
    * > dude rm dude
      | removed: dude |
    * > dude home_file ~/fig/.claude/dudes/dude/CLAUDE.md
      """
      You are dude.
      """
    * > cat ~/.claude/dude/forks/7f1a2b62-3000-4000-8000-000000003003/CLAUDE.md
      """
      You are dude.
      """
