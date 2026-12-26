@roster:switchoff
Feature: On starts an off dude by its job

  Scenario: An off job under a changed session id comes on
    * > dude wren on
      """
      on: wren
      """

  Scenario: Two off jobs found by name only start nothing
    * > dude jay ⑂ dusk on
      """
      failed: jay ⑂ dusk: 2 sessions: 7f1a2b2e, 7f1a2b2f
      """
