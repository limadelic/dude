Feature: Guards
  A guard is a hook that stops a job: the board, a loop or a worktree.

  Rule: Only the card dude gets the board

    @roster:guards
    Scenario: A minion of a dude that is not the card dude is refused the board, other gh commands go through
      * > dude minion < ~/issue.json
        | cards are for @moth, type dude moth WORDS |
      * > dude minion < ~/pr.json

  Rule: Only the human changes a loop

    @roster:guards
    Scenario: A loop goes through only when the human asked for it
      * > dude minion < ~/cron.json
        | only the human changes a loop, they type /loop or dude loops rm N |
      * > dude minion < ~/asked.json

  Rule: An agent that asks for a worktree is stopped

    @roster:stops
    Scenario: An agent with a worktree is stopped and told where to run
      * > dude no_worktree < ~/agent.json
        | Worktrees are not allowed. Run the agent without isolation, in the dom folder on its branch. |
