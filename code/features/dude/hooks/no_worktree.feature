@roster:stops
Feature: No worktree stops an agent that asks for its own worktree

  @hook:agent_with_worktree
  Scenario: An agent with a worktree is stopped and told where to run
    * > dude no_worktree
      | Worktrees are not allowed. Run the agent without isolation, in the dom folder on its branch. |

  Scenario Outline: <case> goes on with no word
    * > dude no_worktree
      """
      """

    @hook:no_isolation
    Examples:
      | case                       |
      | An agent with no isolation |

    @hook:cloud_agent
    Examples:
      | case                  |
      | An agent in the cloud |

    @hook:not_json
    Examples:
      | case                    |
      | A text that is not JSON |
