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
