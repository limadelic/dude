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

  @roster:folders
  Scenario Outline: The main session of a dude can <tool> its own local
    * > dude minion dune.sage <<< '{"session_id":"sid-dune-sage","tool_name":"<tool>","tool_input":{"file_path":"'$HOME'/dune/.claude/silos/sage/CLAUDE.local.md"}}'
      | exit 0 |
    * the output is empty

    Examples:
      | tool  |
      | Edit  |
      | Write |

  @roster:folders
  Scenario Outline: The main session of a dude is denied <case>
    * > dude minion dune.sage <<< '{"session_id":"sid-dune-sage","tool_name":"<tool>","tool_input":{"<key>":"'$HOME'/<path>"}}'
      | "permissionDecision":"deny" |
      | exit 0 |

    Examples:
      | case                        | tool | key       | path                                                         |
      | another file                | Edit | file_path | dune/.claude/silos/sage/notes/.keep                          |
      | the local of another dude   | Edit | file_path | reef/.claude/silos/sage/CLAUDE.local.md                      |
      | another local through dots  | Edit | file_path | dune/.claude/silos/sage/../../../../zed/CLAUDE.local.md      |
      | Bash on its own local       | Bash | command   | dune/.claude/silos/sage/CLAUDE.local.md                      |
      | Bash with its local as file | Bash | file_path | dune/.claude/silos/sage/CLAUDE.local.md                      |
