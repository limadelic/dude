@roster:guards
Feature: Only the human changes a loop

  Scenario: A loop goes through only when the human asked for it
    * > dude minion < ~/cron.json
      | only the human changes a loop, they type /loop or dude loops rm N |
    * > dude minion < ~/asked.json
