@roster:ruler
Feature: Eli puts nothing in the home

  Scenario: Eli of the global leaves the home as it was
    * > dude eli global
    * > ls -A ~
      """
      .claude
      .zshrc
      lane
      """
    * > ls -A ~/.claude
      """
      CLAUDE.md
      """
