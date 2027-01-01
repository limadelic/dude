@roster:sections
Feature: Global sections, and dudes named like a section

  Scenario: A section of the global alone prints like global with its words
    * > dude git
      """
      # GIT

      1  never commit to main

      ## Git flow

      2  push the branch when done
      """

  Scenario: A new dude named like a heading makes the dude and not the section
    * > dude new git
      | made: git |

  @roster:headed
  Scenario: A message of one word to a dude is sent when a heading has that word
    * > dude @haiku Haiku
      | “Haiku” → sent to haiku |

  Scenario: A part of a heading alone is not a section
    * > dude rule
      """
      no dudes yet, start with: dude yolo
      """

  @roster:headed
  Scenario: A dude named like a heading wins over the section
    * > dude haiku
      | ok state: idle pid 4242 |

  @dude:sprig @roster:whoami
  Scenario: The caller's rules come first, then the global rules that no local key has
    * > dude rules
      """
      lark ⑂ sprig
      1  keep the sprouts damp
      global
      - names: one word
      """

  @dude:sprig @roster:whoami
  Scenario: A named dude gets its local section only
    * > dude sprig rules
      """
      lark ⑂ sprig
      1  keep the sprouts damp
      """

  @roster:plainrules
  Scenario: A caller with no name gets the global rules with their rows
    * > dude rules
      """
      global
      - keep the sprouts damp: twice a day
        or more when it is hot
      - names: one word
      """
