@roster:livefinch
Feature: Health
  The name of a dude alone prints its health: its state, its local and its eli.

  Rule: A live dude passes the health check

    Scenario: A live dude passes the health check
      * > dude fig.finch
        | ok state: idle pid 4242 |
        | ok local: ~/fig/CLAUDE.local.md |
        | ok eli |
