@rug @roster:none
Feature: Rug prints the repo of the rug and its global CLAUDE.md

  Scenario: Rug prints the rug repo
    * > dude rug
      """
      rug: limadelic/dude
      """

  Scenario: Rug global prints the global of the rug repo
    * > dude rug global
      """
      # Rules

      - one rule
      """

  @rug:down
  Scenario: Rug global says when GitHub does not answer
    * > dude rug global
      """
      GitHub does not answer
      """

  Scenario: Rug global prints one section of the global of the rug repo
    * > dude rug global rules
      """
      # Rules

      - one rule
      """
