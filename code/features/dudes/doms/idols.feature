Feature: Idols

  Rule: A short name lists the idol of each dom

    @roster:roles
    Scenario: An idol role lists every idol with that role
      * > dude idol finch
        | fig |
        | fig.finch |
        | dev |
        | dev.finch |

  Rule: A full name lists only that idol

    @roster:roles
    Scenario: An idol full name lists only that idol
      * > dude idol fig.finch
        | fig |
        | fig.finch |

  Rule: The name of an idol itself leaves out its dom clones

    @roster:benito
    Scenario: An idol name lists only that idol, not its dom clones
      * > dude idol benito
        | benito |
        | benito |

  Rule: Forks of an idol name list the forks of each match

    @roster:roles
    Scenario: Forks of an idol role list the forks of every idol with that role
      * > dude forks idol finch
        | fig |
        | fig.finch ⑂ sprig |
        | dev |
        | dev.finch ⑂ mint |

    @roster:roles
    Scenario: Forks of an idol full name list only the forks of that idol
      * > dude forks idol fig.finch
        | fig |
        | fig.finch ⑂ sprig |

    @roster:roles
    Scenario: A known idol with no forks lists nothing
      * > dude forks idol sage
        | 0 dudes |

    @roster:benito
    Scenario: Forks of an idol name list the forks of its dom clones
      * > dude forks idol benito
        | elita |
        | elita.benito ⑂ sprout |
        | rec |
        | rec.benito ⑂ pup |

  Rule: A name with a star lists the idols and their forks

    @roster:benito
    Scenario: An idol name with a star lists the idols and their forks
      * > dude idols *benito*
        | benito |
        | benito |
        | elita |
        | elita.benito |
        | elita.benito ⑂ sprout |
        | rec |
        | rec.benito |
        | rec.benito ⑂ pup |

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

  Rule: A fork prints the role line of its idol

    @roster:roledgone
    Scenario: A fork of a removed idol prints the role line of its parent
      * > dude rec.benito ⑂ pup role
        | benito  walks the dogs |

  Rule: A name of another type or of no idol is refused

    @roster:roles
    Scenario: A solo role does not match an idol role
      * > dude solo finch
        | no solo named finch |

    @roster:roles
    Scenario: An unknown idol role fails
      * > dude idol gecko
        | no idol named gecko |
