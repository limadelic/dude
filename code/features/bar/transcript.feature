@roster:stops
Feature: Transcript
  A transcript is the log file of a session.
  Transcript scan reads the transcripts and says when it is complete.

  Rule: Transcript scan says when it is complete

    Scenario: A scan of the transcripts completes
      * > dude transcript scan
        """
        scan complete
        """
