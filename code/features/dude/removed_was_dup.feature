@roster:wasdup
Feature: -rm of a name with two removed dudes that were dude brings back the last one

  Scenario: -rm dude brings back dude2 and leaves dude1 removed
    Given in the folder "fig"
    Given the transcript of session "7f1a2b60-3000-4000-8000-000000003000" exists
    * the transcript of session "7f1a2b64-3000-4000-8000-000000003004" exists
    * > dude -rm dude
      | back: dude2 |
      | exit 0 |
    * the roster row of "dude2" has no "removed"
    * the roster row of "dude2" has no "was"
    * the roster row of "dude1" has "was" set to "dude"
