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
      | verb  | line                                   |
      | todo  | 1  water the sprouts                  |
      | riley | - riley: keep the sprouts in the light |
      | plans | 1  plant the beans                    |

  @dude:sprig
  Scenario: A rules verb with no name adds the global rules that no local key has
    * > dude rules
      """
      lark ⑂ sprig
      1  keep the sprouts damp
      global
      - names: one word
      """

  @dude:moth
  Scenario: A caller with no row and no local above is told to start one
    * > dude todo
      | no local here or above, start one with: dude set KEY WORDS |
