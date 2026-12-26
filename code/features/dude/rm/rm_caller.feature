@roster:cleared @dude:dew
Feature: Rm of a set takes the caller out last

  Scenario: After a clear the caller is still taken out last
    * > dude dom fig rm
      """
      removed: fig
      removed: wren
      removed: dew
      """
