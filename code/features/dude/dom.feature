@roster:zulu
Feature: Dom lists the dudes of a dom

  Scenario: Dom lists its dudes
    * > dude dom zulu
      """
      zulu
        ~zulu.gear
        ~zulu.widget
      """

  Scenario: Unknown dom fails
    * > dude dom nope
      | failed: unknown dom: nope |
