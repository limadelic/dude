@roster:stops
Feature: Transcript
  Transcript scan reads the sessions and says when it is complete.

  Rule: Transcript scan says when it is complete

    Scenario: A scan of the transcripts completes
      * > dude transcript scan
        """
        scan complete
        """
