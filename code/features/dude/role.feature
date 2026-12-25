@roster:roled
Feature: Dude role prints the role line of idols and cores

  Scenario: The idols of a set print their own role line
    * > dude idols role
      | benito  walks the dogs |
      | fig.finch  keeps the fig nest |

  Scenario: The cores of a set print their own role line, with no forks
    * > dude cores role
      | otter  runs the otter core |
