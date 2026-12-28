@roster:roled
Feature: Dude role prints the role line of idols and dons

  Scenario: The idols of a set print their own role line
    * > dude idols role
      | benito  walks the dogs |
      | fig.finch  keeps the fig nest |

  Scenario: A don prints its own role line
    * > dude otter role
      | otter  runs the otter core |
