@roster:offlive
Feature: Off of a dude with no roster row stops its live job

  Scenario: Off stops the live job and not the stopped one of the same name
    * > dude fin off
      """
      off: fin
      """
    * > dude fin off
      """
      fin is off already
      """
