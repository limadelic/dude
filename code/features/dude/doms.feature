@roster:finches
Feature: Dude doms

  Scenario: Each dom shows its emoji and its count, with no don or path
    * > dude doms
      | 🎳 plum | 3 |
      | 🔴 fig  | 3 |
    * > dude doms
      | (plum.finch) |
      | (~/)         |
      | (bowl)       |
      | exit 0       |

  Scenario: Each count is the rows of dude dom
    * > dude dom plum
      | plum       |
      | plum.finch |
      | otter      |
    * > dude dom fig
      | fig       |
      | fig.finch |
      | fig.heron |
    * > dude doms
      | 🎳 plum | 3 |
      | 🔴 fig  | 3 |
