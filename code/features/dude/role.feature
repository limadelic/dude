@roster:roled
Feature: Dude role prints the role line of idols and cores

  Scenario: The idols of a set print their own role line
    * > dude idols role
      | exit 0 |
    * the screen shows
      """
      benito  walks the dogs
      fig.finch  keeps the fig nest
      """

  Scenario: The cores of a set print their own role line, with no forks
    * > dude cores role
      | exit 0 |
    * the screen shows
      """
      otter  runs the otter core
      """

  Scenario: A dom clone named alone prints the role line of its idol
    * > dude silo rec.benito role
      | exit 0 |
    * the screen shows
      """
      benito  walks the dogs
      """

  Scenario: A fork named alone prints the role line of its core
    * > dude silo otter ⑂ dew role
      | exit 0 |
    * the screen shows
      """
      otter  runs the otter core
      """
