@roster:talk
Feature: Who may talk

  Rule: The human may send words with no labels to any dude

    Scenario: A human with no session sends words with no labels and is not refused
      * > dude dune.reed hi there
        """
        “hi there” → sent to dune.reed
        """

  Rule: Only the dude it is from may talk to it or wake it

    @dude:kid
    Scenario: A stranger's words to a dude with a from are refused
      * > dude dune.sage hi there
        """
        only dew talks to sage, send it to dew
        """

    @dude:kid
    Scenario: A stranger's on for a dude with a from is refused
      * > dude dune.sage on
        """
        only dew talks to sage, send it to dew
        """

  Rule: A role that needs labels refuses words with none

    @dude:kid
    Scenario: Words with no labels to a role that needs them are refused
      * > dude dune.reed hi there
        """
        reed only does charts, with target:, steps: and expected:
        """
