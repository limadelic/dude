@roster:renaming
Feature: Mv keeps a dude as the same dude under its new name

  Scenario: A live dude keeps its job, session and color
    Given the job "7f1a2b20" of session "7f1a2b30-3000-4000-8000-000000003001" has these keys
      | key | value |
      | color | green |
    * > dude silo otter mv wren
      | otter is wren now |
      | exit 0 |
    * the job "7f1a2b20" has these keys
      | key | value |
      | name | wren |
      | sessionId | 7f1a2b30-3000-4000-8000-000000003001 |
      | color | green |

  Scenario: Off, mv and on keep the session, color, label, originCwd and order
    Given the job "7f1a2b20" of session "7f1a2b30-3000-4000-8000-000000003001" has these keys
      | key | value |
      | color | green |
      | cwd | /made/label  🎳 |
      | originCwd | /made/origin  🎳 |
      | order | 6 |
    * > dude silo otter off
      | off: otter |
      | exit 0 |
    * > dude silo otter mv wren
      | otter is wren now |
      | exit 0 |
    * > dude silo wren on
      | on: wren |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b30 |
      | rm 7f1a2b30 |
      | --bg --name wren --resume 7f1a2b30-3000-4000-8000-000000003001 |
    * the job "1a2b3c4d" has these keys
      | key | value |
      | name | wren |
      | color | green |
      | cwd | /made/label  🎳 |
      | originCwd | /made/origin  🎳 |
      | order | 6 |

  Scenario: Off, mv and on of a dude that runs in its own home folder wake in the new folder
    Given the agent row of session "7f1a2b30-3000-4000-8000-000000003001" runs in "$HOME/fig/.claude/silos/otter"
    * the job "7f1a2b20" of session "7f1a2b30-3000-4000-8000-000000003001" has these home keys
      | key | value |
      | color | green |
      | cwd | $HOME/fig/.claude/silos/otter |
      | originCwd | $HOME/fig/.claude/silos/otter |
    * > dude silo otter off
      | off: otter |
      | exit 0 |
    * > dude silo otter mv wren
      | otter is wren now |
      | exit 0 |
    * > dude silo wren on
      | on: wren |
      | exit 0 |
    * the job "1a2b3c4d" has these home keys
      | key | value |
      | color | green |
      | cwd | $HOME/fig/.claude/silos/wren |
      | originCwd | $HOME/fig/.claude/silos/wren |

  Scenario: Off, mv and on of a fork in its moved home folder wake in the new folder
    Given the agent row of session "7f1a2b30-3000-4000-8000-000000003002" runs in "$HOME/fig/.claude/silos/otter"
    * the job "7f1a2b21" of session "7f1a2b30-3000-4000-8000-000000003002" has these home keys
      | key | value |
      | name | otter ⑂ dew |
      | cwd | $HOME/fig/.claude/silos/otter |
      | originCwd | $HOME/fig/.claude/silos/otter |
    * > dude silo otter ⑂ dew off
      | off: otter ⑂ dew |
      | exit 0 |
    * > dude silo otter mv wren
      | otter is wren now |
      | exit 0 |
    * > dude silo wren ⑂ dew on
      | on: wren ⑂ dew |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b30 |
      | rm 7f1a2b30 |
      | --bg --name wren ⑂ dew --resume 7f1a2b30-3000-4000-8000-000000003002 |
    * the job "1a2b3c4d" has these home keys
      | key | value |
      | cwd | $HOME/fig/.claude/silos/wren |
      | originCwd | $HOME/fig/.claude/silos/wren |
