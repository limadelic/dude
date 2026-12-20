@roster:moving
Feature: Move a silo to another dom

  Scenario: Move puts the silo in the dom and shows the old and the new folder
    * > dude silo wren move plum
      | moved wren: | dom/fig  🔴 → |
      | → | dom/plum  🎳 |
    * > dude dom plum
      | wren |
    * > dude dom fig -forks
      | (wren) |
    * > dude silo wren move plum
      | wren is in plum already |
      | exit 0 |

  Scenario: A name with spaces needs no quotes
    * > dude silo wren ⑂ dew move plum
      | moved wren ⑂ dew: | dom/plum  🎳 |
    * > dude silo wren move plum
      | moved wren: | dom/plum  🎳 |

  Scenario: A silo that is in the dom already does not change
    * > dude silo wren move fig
      | wren is in fig already |
      | (moved) |
      | exit 0 |

  Scenario: An unknown silo fails with its name
    * > dude silo gecko move plum
      | no silo named gecko |
      | exit 1 |

  Scenario: A forked dom with the folder of its parent is a new place
    * > dude silo wren move fig ⑂ feat
      | moved wren: | dom/fig  🔴 → |
      | → | dom/fig ⑂ feat |
    * > dude dom fig ⑂ feat
      | wren |
    * > dude dom fig -forks
      | (wren) |

  Scenario: A silo that moves there and back keeps its history
    * the history of "wren" is saved
    * > dude silo wren move plum
    * > dude silo wren move fig
      | moved wren: | dom/fig  🔴 |
    * the history of "wren" is unchanged
    * > dude silo wren move plum
      | moved wren: | dom/plum  🎳 |
    * the history of "wren" is unchanged

  Scenario: A fork moves by its fork name
    * > dude fork dew move plum
      | moved wren ⑂ dew: | dom/plum  🎳 |
