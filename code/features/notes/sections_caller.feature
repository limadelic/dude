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
  Scenario: A caller with no row is told to ask for one
    * > dude todo
      | failed: No local for moth: ask dude to add your row. |
