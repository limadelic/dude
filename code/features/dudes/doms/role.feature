Feature: Role
  A role is the line that says the job of an idol or a don.
  Role prints that line.

  Rule: An idol or a don prints its role line

    @roster:roled
    Scenario: A don prints its own role line
      * > dude otter role
        | otter  runs the otter core |

    @roster:roled
    Scenario: The idols of a set print their own role line
      * > dude idols role
        | benito  walks the dogs |
        | fig.finch  keeps the fig nest |

  Rule: A fork prints the role line of its idol

    @roster:roledgone
    Scenario: A fork of a removed idol prints the role line of its parent
      * > dude rec.benito ⑂ pup role
        | benito  walks the dogs |
