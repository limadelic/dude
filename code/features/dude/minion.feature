Feature: Minion denies the main session of a dude legwork

  @roster:stops
  Scenario Outline: The main session of a dude is denied its <tool> call
    * > dude minion dune.sage <<< '{"session_id":"sid-dune-sage","tool_name":"<tool>","tool_input":{}}'
      | "permissionDecision":"deny" |
    * the output is one line
    * > dude minion dune.sage <<< '{"session_id":"sid-dune-sage","tool_name":"<tool>","tool_input":{}}'
      | exit 0 |

    Examples:
      | tool  |
      | Bash  |
      | Edit  |
      | Write |

  @roster:stops
  Scenario: A subagent of a dude is not denied
    * > dude minion dune.sage <<< '{"session_id":"sid-dune-sage","agent_id":"a1","tool_name":"Bash","tool_input":{}}'
      | exit 0 |
    * the output is empty

  @roster:stops
  Scenario: A fork of a dude is not denied
    * > dude minion dune.sage <<< '{"session_id":"sid-dune-sage-ember","tool_name":"Bash","tool_input":{}}'
      | exit 0 |
    * the output is empty

  @roster:stops
  Scenario: Another dude is not denied
    * > dude minion reed <<< '{"session_id":"sid-dune-sage","tool_name":"Bash","tool_input":{}}'
      | exit 0 |
    * the output is empty

  @roster:stops
  Scenario: Another tool of the main session is not denied
    * > dude minion dune.sage <<< '{"session_id":"sid-dune-sage","tool_name":"Read","tool_input":{}}'
      | exit 0 |
    * the output is empty
