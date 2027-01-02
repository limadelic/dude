Feature: A minion and its shell in the background

  @roster:stops @hook:bash_background_of_minion @jobs:minion/new
  Scenario: A minion asks for a Bash in the background and is refused
    * > dude minion > ~/answer.json
    * > jq . ~/answer.json
      """
      {
        "hookSpecificOutput": {
          "hookEventName": "PreToolUse",
          "permissionDecision": "deny",
          "permissionDecisionReason": "no shell in the background for a minion: run it in the foreground, or report"
        }
      }
      """

  @roster:stops @hook:foreground_of_minion @jobs:minion/new
  Scenario: A minion asks for a Bash in the foreground
    * > dude minion

  @roster:stops @hook:bypass_foreground_of_minion
  Scenario: A minion in bypass mode gets its Bash wrapped with the time left
    * > dude minion > ~/answer.json
    * > jq . ~/answer.json | sed 's|(/.*/bin/|(.../bin/|'
      """
      {
        "hookSpecificOutput": {
          "hookEventName": "PreToolUse",
          "updatedInput": {
            "command": "trap 'echo \"time is up for this command, take a smaller one\" >&2; exit 143' TERM\n(.../bin/dude minion timer 119 $$ >/dev/null 2>&1 &)\nls",
            "run_in_background": false
          }
        }
      }
      """
