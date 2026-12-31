Feature: A dude does not send the same job again

  @roster:stops @dude:dune.sage @jobs:again_stopped
  Scenario: A dude cannot send the job "cut the docs" again after its minion was stopped for time
    * > Agent(cut the docs)
      | same job as the minion that was stopped, cut it smaller |

  @roster:stops @dude:dune.sage @jobs:again_stopped
  Scenario: A dude can send another job after its minion was stopped for time
    * > Agent(read the plan, model haiku)
      | allowed |
