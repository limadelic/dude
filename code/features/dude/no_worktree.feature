@roster:stops
Feature: No worktree stops an agent that asks for its own worktree

  Scenario: An agent with a worktree is stopped and told where to run
    * > dude no_worktree <<< '{"tool_name":"Agent","tool_input":{"isolation":"worktree"}}'
      | Worktrees are not allowed. Run the agent without isolation, in the dom folder on its branch. |

  Scenario Outline: <case> goes on with no word
    * > dude no_worktree <<< '<input>'
    * the output is empty

    Examples:
      | case                         | input                                                      |
      | An agent with no isolation   | {"tool_name":"Agent","tool_input":{}}                      |
      | An agent in the cloud        | {"tool_name":"Agent","tool_input":{"isolation":"remote"}}  |
      | A call with no tool input    | {"tool_name":"Agent"}                                      |
      | A text that is not JSON      | not json                                                   |
