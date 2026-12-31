@roster:moving
Feature: Move a dude to another dom

  Scenario: Move puts the dude in the dom and shows the old and the new folder
    * > dude wren mv plum
      | moved wren: ~/dom/fig  🔴 → ~/dom/plum  🎳 |
    * > dude ls
      """
      🎳 plum
        1  wren
        2  wren ⑂ dew
      """
    * > dude wren mv plum
      | wren is in plum already |

  Scenario: A name with spaces needs no quotes
    * > dude wren ⑂ dew mv plum
      | moved wren ⑂ dew: ~/dom/fig  🔴 → ~/dom/plum  🎳 |
    * > dude wren mv plum
      | moved wren: ~/dom/fig  🔴 → ~/dom/plum  🎳 |

  Scenario: A dude that is in the dom already does not change
    * > dude wren mv fig
      """
      wren is in fig already
      """

  Scenario: An unknown dude fails with its name
    * > dude gecko mv plum
      | no dude named gecko |

  @roster:renaming
  Scenario: A dom without mv says how to move
    * > dude otter dom plum
      | move it with: dude otter mv dom plum |

  @roster:renaming
  Scenario: A dom without mv says how to move for a role
    * > dude oak dom plum
      | move it with: dude oak mv dom plum |

  Scenario: A forked dom with the folder of its parent is a new place
    * > dude wren mv fig ⑂ feat
      | moved wren: ~/dom/fig  🔴 → ~/dom/fig ⑂ feat |
    * > dude ls
      """
      fig ⑂ feat
        1  wren
        2  wren ⑂ dew
      """

  Scenario: A dude that moves there and back
    * > dude wren mv plum
      | moved wren: ~/dom/fig  🔴 → ~/dom/plum  🎳 |
    * > dude wren mv fig
      | moved wren: ~/dom/plum  🎳 → ~/dom/fig  🔴 |
    * > dude wren mv plum
      | moved wren: ~/dom/fig  🔴 → ~/dom/plum  🎳 |

  Scenario: A fork moves by its fork name
    * > dude fork dew mv plum
      | moved wren ⑂ dew: ~/dom/fig  🔴 → ~/dom/plum  🎳 |

  @roster:offfork
  Scenario: An off fork stops the move before any write
    * > dude wren mv plum
      | wren ⑂ dew is off |
    * > dude dom fig
      """
      🔴 fig
        ~wren
      """

  @roster:switched
  Scenario: An off dude stops the move before any write
    * > dude wren mv elm
      | wren is off |
    * > dude dom plum
      """
      🎳 plum
        ~finch
        gull
        heron
        otter
        tern
        wren
      """

  @roster:leftfork
  Scenario: A removed fork stays behind and gets no line of its own
    * > dude wren mv plum
      """
      moved wren: ~/dom/fig  🔴 → ~/dom/plum  🎳
      """
    * > dude dom plum
      """
      🎳 plum
        ~wren
      """

  Scenario: The words dom and fork name the place
    * > dude forks wren* mv dom fig fork feat
      | moved wren ⑂ dew: ~/dom/fig  🔴 → ~/dom/fig ⑂ feat |
    * > dude dom fig ⑂ feat
      | wren ⑂ dew |

  Scenario: A dom that does not exist changes nothing
    * > dude wren mv dom gecko
      | unknown dom: gecko |
    * > dude dom fig
      """
      🔴 fig
        wren
        wren ⑂ dew
      """

  Scenario: A dude cannot move into a removed dom
    * > dude dom fig rm
      | removed: 🔴 fig      |
      | removed: wren       |
      | removed: wren ⑂ dew |
    * > dude wren mv dom fig
      | dom fig is removed |
    * > dude dom fig
      | unknown dom: fig |

  Scenario Outline: Move refuses a set that is everybody and moves nothing
    * > dude <words>
      | that means more than one dude: name one |
    * > dude dom fig
      | wren |
    * > dude dom plum

    Examples:
      | words                  |
      | ls mv dom plum         |
      | ls mv plum             |
      | * mv dom plum          |
      | ls -*wren* mv dom plum |
      | ls -color mv dom plum  |
