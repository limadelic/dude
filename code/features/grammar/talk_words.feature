@roster:talk
Feature: Words and on to a dude are checked by its from and its labels

  @dude:kid
  Scenario: A stranger's words to a dude with a from are refused
    * > dude dune.sage hi there
      """
      failed: only dew talks to sage, send it to dew
      """

  @dude:kid
  Scenario: Words with no labels to a role that needs them are refused
    * > dude dune.reed hi there
      """
      failed: reed only does charts, with target:, steps: and expected:
      """

  @dude:kid
  Scenario: A stranger's on for a dude with a from is refused
    * > dude dune.sage on
      """
      failed: only dew talks to sage, send it to dew
      """

  Scenario: A human with no session sends words with no labels and is not refused
    * > dude dune.reed hi there
      """
      “hi there” → sent to dune.reed
      """
