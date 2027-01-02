Feature: How to send a minion

  @roster:stops
  Scenario Outline: The main session of a dude is told how to send <agent>
    * > dude minion < ~/agent/<input>
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"<reason>"}}
      """

    Examples:
      | agent                        | input                  | reason                                         |
      | a minion in the foreground   | agent_foreground.json  | send the minion in the background              |
      | a fork                       | agent_fork.json        | send a haiku minion, not a fork                |
      | a minion not on haiku        | agent_not_haiku.json   | send the minion with model haiku               |
      | a minion with no owner       | agent_no_owner.json    | open the prompt with owner: NAME, one of @reed |
      | a minion for the job of reed | agent_other_owner.json | that is the job of @reed, send it there        |

  @roster:stops
  Scenario: The main session of a dude can send a minion on haiku in the background
    * > dude minion < ~/agent/agent_haiku_background.json
    * > dude minion < ~/agent/agent_foreground.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion in the background"}}
      """

  @roster:agents
  Scenario Outline: The main session of a dude can send a minion on haiku by <file>
    * > dude minion < ~/agent/<input>
    * > dude minion < ~/agent/agent_home_sonnet.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion with model haiku"}}
      """

    Examples:
      | file                 | input                    |
      | its own file         | agent_home_haiku.json    |
      | the file of the work | agent_project_haiku.json |

  @roster:agents
  Scenario: The main session of a dude can send a minion with no text to read
    * > dude minion < ~/agent/agent_no_text.json
    * > dude minion < ~/agent/agent_home_sonnet.json
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"send the minion with model haiku"}}
      """
