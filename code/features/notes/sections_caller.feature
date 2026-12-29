@roster:whoami
Feature: A verb with no name acts on the caller's own dude

  @dude:sprig
  Scenario Outline: A section verb with no name shows the caller's section
    * > dude <verb>
      """
      lark ⑂ sprig
      <line>
      """
    Examples:
      | verb  | line                            |
      | todo  | - water the sprouts             |
      | riley | - keep the sprouts in the light |
      | rules | - keep the sprouts damp         |
      | plans | - plant the beans               |

  @dude:moth
  Scenario: A caller with no row and no local above is told to start one
    * > dude todo
      | no local here or above, start one with: dude edit KEY WORDS |

  @roster:none
  Scenario: A section word with no dude at all follows the folder like local
    * > dude todo
      | no local here or above, start one with: dude edit KEY WORDS |
