@roster:moving
Feature: Move a silo to another dom

  Scenario: Move puts the silo in the dom and shows the old and the new folder
    * > dude silo wren mv plum
      | moved wren: | dom/fig  🔴 → |
      | → | dom/plum  🎳 |
    * > dude dom plum
      | wren |
    * > dude dom fig -forks
      | (wren) |
    * > dude silo wren mv plum
      | wren is in plum already |
      | exit 0 |

  Scenario: A name with spaces needs no quotes
    * > dude silo wren ⑂ dew mv plum
      | moved wren ⑂ dew: | dom/plum  🎳 |
    * > dude silo wren mv plum
      | moved wren: | dom/plum  🎳 |

  Scenario: A silo that is in the dom already does not change
    * > dude silo wren mv fig
      | wren is in fig already |
      | (moved) |
      | exit 0 |

  Scenario: An unknown silo fails with its name
    * > dude silo gecko mv plum
      | no dude named gecko |
      | exit 1 |

  Scenario: A forked dom with the folder of its parent is a new place
    * > dude silo wren mv fig ⑂ feat
      | moved wren: | dom/fig  🔴 → |
      | → | dom/fig ⑂ feat |
    * > dude dom fig ⑂ feat
      | wren |
    * > dude dom fig -forks
      | (wren) |

  Scenario: A silo that moves there and back keeps its history
    * the history of "wren" is saved
    * > dude silo wren mv plum
    * > dude silo wren mv fig
      | moved wren: | dom/fig  🔴 |
    * the history of "wren" is unchanged
    * > dude silo wren mv plum
      | moved wren: | dom/plum  🎳 |
    * the history of "wren" is unchanged

  Scenario: A fork moves by its fork name
    * > dude fork dew mv plum
      | moved wren ⑂ dew: | dom/plum  🎳 |

  Scenario: The words dom and fork name the place
    * > dude forks wren* mv dom fig fork feat
      | moved wren ⑂ dew: | dom/fig  🔴 → |
      | → | dom/fig ⑂ feat |
    * > dude dom fig ⑂ feat
      | wren ⑂ dew |

  Scenario: A dom that does not exist changes nothing
    * > dude silo wren mv dom gecko
      | unknown dom: gecko |
      | exit 1 |
    * > dude dom fig
      | wren |
      | (gecko) |

  Scenario: A silo cannot move into a removed dom
    * > dude dom fig rm
      | exit 0 |
    * > dude silo wren mv dom fig
      | failed: dom fig is removed |
      | exit 1 |
    * > dude dom fig
      | wren |

  Scenario Outline: Move refuses a set that is everybody and moves nothing
    * > dude <words>
      | failed: set too wide |
      | exit 1 |
    * > dude dom fig
      | wren |
    * > dude dom plum
      | (wren) |

    Examples:
      | words                  |
      | ls mv dom plum         |
      | ls mv plum             |
      | * mv dom plum          |
      | ls -*wren* mv dom plum |
      | ls -color mv dom plum  |
