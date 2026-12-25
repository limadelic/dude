@roster:looped
Feature: Dude loops

  Scenario: The loops list the looped dudes
    * > dude loops
      """
      1  dune.sage  At 9:00 AM       sweep the dunes
      2  reef.kelp  Every 5 minutes  check the tide
      """

  Scenario: A dom lists its own loops
    * > dude dom reef loops
      """
      1  reef.kelp  Every 5 minutes  check the tide
      """
