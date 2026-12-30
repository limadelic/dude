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
      - two rule
      """

  @rug:down
  Scenario: Rug global says when GitHub does not answer
    * > dude rug global
      """
      GitHub does not answer
      """

  @rug:down
  Scenario: Rug global cp says when GitHub does not answer
    * > dude rug global cp
      """
      GitHub does not answer
      """

  Scenario: Rug global cp copies the global of the rug into an empty home
    * > dude rug global cp
      """
      copied: global
      """
    * > dude global
      """
      # Rules

      - one rule
      - two rule
      """

  Scenario: Rug global cp says so the second time
    * > dude rug global cp
      """
      copied: global
      """
    * > dude rug global cp
      | there is a global already, nothing copied |

  @roster:sections
  Scenario: Rug global cp keeps the global of a home that has one
    * > dude rug global cp
      | there is a global already, nothing copied |
    * > dude global baby
      """
      ## BABY STEPS

      - break it small 🌊
      """

  Scenario: Rug global prints one section of the global of the rug repo
    * > dude rug global rules
      """
      # Rules

      - one rule
      - two rule
      """

  Scenario: Rug prints one section of the rug repo with its items numbered
    * > dude rug rules
      """
      # Rules

      1  one rule
      2  two rule
      """

  Scenario: Rug says when the section is not there
    * > dude rug nope
      | no section named nope |

  @rug:down
  Scenario: Rug section says when GitHub does not answer
    * > dude rug rules
      """
      GitHub does not answer
      """
