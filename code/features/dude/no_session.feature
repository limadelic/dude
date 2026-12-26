@roster:plain
Feature: A message with no session says so in one line

  Scenario Outline: <line> with no session is refused in one line
    * > dude <line>
      """
      failed: no dude running
      """

    Examples:
      | line         |
      | tell dew hi  |
      | ask dew hi   |
      | reply dew hi |
      | sub hi       |
      | abide        |
