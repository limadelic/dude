@roster:livefinch
Feature: Dude names a missing claude in one line

  Scenario: A silo command with no claude on the PATH says so and exits 1
    Given claude is not on the PATH
    * > dude silo fig.finch on
      | claude is not on PATH |
      | (Errno) |
      | exit 1 |
