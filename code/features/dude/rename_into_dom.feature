@roster:renaming
Feature: Mv renames a dude and moves it into a dom in one command

  Scenario: The dude gets the new name and moves into the dom
    * > dude otter mv wren dom plum
      | moved wren: | dom/fig  🔴 → |
      | → | dom/plum  🎳 |
    * the output has the line "otter is wren now"
    * the roster row of "wren" is
      | dom | plum |
      | type | solo |
      | id | 7f1a2b30-3000-4000-8000-000000003001 |
      | emoji | 🪨 |
      | home | $HOME/plum/.claude/dudes/wren |
    * the session of "wren" is in the folder "dom/plum  🎳"
    * the Locals of "plum/.claude/dudes/wren/CLAUDE.local.md" are
      | - dew: $HOME/plum/.claude/dudes/wren/CLAUDE.local.dew.md |
    * there is no roster row of "otter"
    * > dude dom plum
      | crow |
      | jay |
      | wren |

  Scenario: The new name may be the name of the dom
    * > dude otter mv plum dom plum
      | moved plum: | dom/fig  🔴 → |
      | → | dom/plum  🎳 |
    * the output has the line "otter is plum now"
    * the roster row of "plum" is
      | dom | plum |
      | type | solo |
      | id | 7f1a2b30-3000-4000-8000-000000003001 |
      | emoji | 🪨 |
      | home | $HOME/plum/.claude/dudes/plum |
    * the session of "plum" is in the folder "dom/plum  🎳"
    * there is no roster row of "otter"

  Scenario: A fork gets the new name and moves into the dom
    * > dude fork dew mv fog dom plum
      | moved fog: | dom/fig  🔴 → |
      | → | dom/plum  🎳 |
    * the output has the line "otter ⑂ dew is fog now"
    * the session of "fog" is in the folder "dom/plum  🎳"

  Scenario: A fork that moves into a home that is there keeps its files
    Given the file "plum/.claude/dudes/crowd/CLAUDE.md" under the home is written as "the rules there"
    And the file "plum/.claude/dudes/crowd/CLAUDE.local.md" under the home is written as "the local there"
    * > dude otter ⑂ dew mv crowd dom plum
      | moved crowd: | dom/fig  🔴 → |
      | → | dom/plum  🎳 |
    * the file "plum/.claude/dudes/crowd/CLAUDE.md" under the home says "the rules there"
    * the file "plum/.claude/dudes/crowd/CLAUDE.local.md" under the home says "dew keeps its rules"
    * the file "plum/.claude/dudes/crowd/CLAUDE.local.md.bak" under the home says "the local there"

  Scenario: A name that is taken changes nothing
    * > dude otter mv heron dom plum
      | failed: heron is there already |
    * the exit is 1
    * the roster row of "otter" is
      | dom | fig |
      | type | solo |
      | id | 7f1a2b30-3000-4000-8000-000000003001 |
      | emoji | 🪨 |
      | home | $HOME/fig/.claude/silos/otter |

  Scenario: A dom that does not exist changes nothing
    * > dude otter mv wren dom gecko
      | unknown dom: gecko |
    * the exit is 1
    * the roster row of "otter" is
      | dom | fig |
      | type | solo |
      | id | 7f1a2b30-3000-4000-8000-000000003001 |
      | emoji | 🪨 |
      | home | $HOME/fig/.claude/silos/otter |

  Scenario: A fork leaves its parent, moves into a dom and keeps its color
    * the job "7f1a2b21" of session "7f1a2b30-3000-4000-8000-000000003002" has these keys
      | key | value |
      | color | orange |
    * the roster also has the fork "otter ⑂ fern" of "otter" in dom "fig"
    * > dude otter ⑂ dew mv crowd dom plum
      | moved crowd: | dom/fig  🔴 → |
      | → | dom/plum  🎳 |
    * the output has the line "otter ⑂ dew is crowd now"
    * the roster row of "crowd" is
      | dom | plum |
      | type | solo |
      | id | 7f1a2b30-3000-4000-8000-000000003002 |
      | emoji | 🪨 |
      | home | $HOME/plum/.claude/dudes/crowd |
    * the job "7f1a2b21" has these keys
      | key | value |
      | color | orange |
    * the file "plum/.claude/dudes/crowd/CLAUDE.local.md" under the home says "dew keeps its rules"
    * the file "fig/.claude/silos/otter/CLAUDE.local.dew.md" under the home is not there
    * the Locals of "fig/.claude/silos/otter/CLAUDE.local.md" are
      | - fern: $HOME/fig/.claude/silos/otter/CLAUDE.local.fern.md |
    * > dude dom plum
      | crow |
      | jay |
      | crowd |
    * the session of "crowd" is in the folder "dom/plum  🎳"
    * > dude crowd off
      | off: crowd |
    * > dude crowd on
      | on: crowd |
    * the job "1a2b3c4d" has these keys
      | key | value |
      | color | orange |
    * these claude calls were made
      | stop 7f1a2b30 |
      | rm 7f1a2b30 |
      | --bg --name crowd --resume 7f1a2b30-3000-4000-8000-000000003002 |
    * the last launch was in the folder "$HOME/plum"
