Feature: New leaves nothing when it fails

  @claude:broken_then_good
  Scenario: A failed new can be tried again
    * > dude new robin
      """
      failed: the job did not start
      """
    * > dude ls
      """
      """
    * > dude new robin
      | made: robin |
