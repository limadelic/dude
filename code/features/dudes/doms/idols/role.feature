Feature: Role

  Rule: An idol or a don prints its role line

    @roster:roled
    Scenario: The idols of a set print their own role line
      * > dude idols role
        | benito  walks the dogs |
        | fig.finch  keeps the fig nest |

    @roster:roled
    Scenario: A don prints its own role line
      * > dude otter role
        | otter  runs the otter core |

  Rule: A fork prints the role line of its parent

    @roster:roledgone
    Scenario: A fork of a removed idol prints the role line of its parent
      * > dude rec.benito ⑂ pup role
        | benito  walks the dogs |
