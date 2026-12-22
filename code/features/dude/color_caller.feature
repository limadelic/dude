@roster:whoami
Feature: A color with no set acts on the caller's own color

  Scenario: Color with no name prints the caller's color
    * I am lark ⑂ sprig
    * > dude color
      | green | green |
      | exit 0 |  |
    * the output is one line

  Scenario: A caller with no color key prints default
    * I am dusk
    * > dude color
      | default | default |
      | exit 0 |  |
    * the output is one line

  Scenario: Color with a name sets the caller's color only
    * I am lark ⑂ sprig
    * the sessions are saved
    * > dude color red
      | exit 0 |
    * only the color of job "lark ⑂ sprig" changed to "red"

  Scenario: Color default clears the caller's color only
    * I am lark ⑂ sprig
    * the sessions are saved
    * > dude color default
      | exit 0 |
    * only the color of job "lark ⑂ sprig" changed to "default"

  Scenario: A color with a set is still a filter
    * > dude silos color
      | lark | blue |
      | (lark ⑂ sprig) |  |
      | (dusk) |  |
      | exit 0 |  |
