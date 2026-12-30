Feature: New leaves nothing when it fails

  @claude:broken_then_good @settings:yes
  Scenario: A failed new can be tried again
    * > dude new robin
      """
      the job did not start
      """
    * > dude ls
      | no dudes yet, make one with: dude new |
    * > dude new robin
      | made: robin |
