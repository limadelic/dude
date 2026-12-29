@roster:stops
Feature: Hooks with a word that is not on or off print the usage

  Scenario: Any other word prints the usage
    * > dude hooks nope
      | Usage: dude hooks [on\|off] |
    * > ls -A ~/.claude
      """
      agents
      dude
      projects
      sessions
      """
