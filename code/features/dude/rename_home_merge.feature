@roster:renaming
Feature: A dude named as its dom moves in with its session and its home

  Scenario: The dude keeps its session and home, and both homes merge
    Given the roster also has the solo "fig.plum" in dom "fig" with home "$HOME/fig/.claude/silos/plum" and id "7f1a2b30-3000-4000-8000-000000003011"
    And the claude job "7f1a2b31" named "plum" with session "7f1a2b30-3000-4000-8000-000000003011" is live
    And the transcript of session "7f1a2b30-3000-4000-8000-000000003011" exists
    And the job "7f1a2b31" of session "7f1a2b30-3000-4000-8000-000000003011" is named "plum" with color "orange"
    And the file "fig/.claude/silos/plum/CLAUDE.md" under the home is written as "You are plum, a solo of fig."
    And the file "fig/.claude/silos/plum/CLAUDE.local.md" under the home is written as "# plum"
    And the file "fig/.claude/silos/plum/.claude/skills/rules.md" under the home is written as "rules of plum"
    And the file "plum/.claude/dudes/plum/CLAUDE.md" under the home is written as "You are plum, a solo of plum."
    And the file "plum/.claude/dudes/plum/CLAUDE.local.md" under the home is written as "# the plum there"
    And the file "plum/.claude/dudes/plum/handover.md" under the home is written as "handover"
    * > dude fig.plum mv plum dom plum
      | moved plum: | dom/fig  🔴 → |
      | → | dom/plum  🎳 |
    * the output has the line "fig.plum is plum now"
    * the output has the line "both had CLAUDE.local.md: the old one is CLAUDE.local.md.bak"
    * the output has the line "both had CLAUDE.md: the old one is CLAUDE.md.bak"
    * the file "plum/.claude/dudes/plum/CLAUDE.md" under the home says "You are plum, a solo of plum."
    * the file "plum/.claude/dudes/plum/CLAUDE.md.bak" under the home says "You are plum, a solo of fig."
    * the file "plum/.claude/dudes/plum/CLAUDE.local.md" under the home says "# plum"
    * the file "plum/.claude/dudes/plum/CLAUDE.local.md.bak" under the home says "# the plum there"
    * the file "plum/.claude/dudes/plum/handover.md" under the home says "handover"
    * the file "plum/.claude/dudes/plum/.claude/skills/rules.md" under the home says "rules of plum"
    * the folder "fig/.claude/silos/plum" is not in the home
    * the roster row of "plum" is
      | dom | plum |
      | type | solo |
      | id | 7f1a2b30-3000-4000-8000-000000003011 |
      | emoji | 🪨 |
      | home | $HOME/plum/.claude/dudes/plum |
    * there is no roster row of "fig.plum"
    * the job "7f1a2b31" has these keys
      | key | value |
      | color | orange |
    * > dude don plum
      | 🎳 plum |
      | exit 0 |

  Scenario: A home that another dude shares stays where it is
    Given the roster also has the solo "fig.plum" in dom "fig" with home "$HOME/fig/.claude/silos/plum" and id "7f1a2b30-3000-4000-8000-000000003011"
    And the roster also has the solo "fig.reed" in dom "fig" with a shared home "$HOME/fig/.claude/silos/plum" and id "7f1a2b30-3000-4000-8000-000000003012"
    And the claude job "7f1a2b31" named "plum" with session "7f1a2b30-3000-4000-8000-000000003011" is live
    And the job "7f1a2b31" of session "7f1a2b30-3000-4000-8000-000000003011" is named "plum" with color "orange"
    And the transcript of session "7f1a2b30-3000-4000-8000-000000003011" exists
    And the file "fig/.claude/silos/plum/CLAUDE.md" under the home is written as "You are plum."
    * > dude fig.plum mv plum dom plum
      | moved plum: | dom/fig  🔴 → |
      | → | dom/plum  🎳 |
    * the output has the line "fig.plum is plum now"
    * the file "fig/.claude/silos/plum/CLAUDE.md" under the home says "You are plum."
    * the roster row of "plum" is
      | dom | plum |
      | type | solo |
      | id | 7f1a2b30-3000-4000-8000-000000003011 |
      | emoji | 🪨 |
      | home | $HOME/fig/.claude/silos/plum |
