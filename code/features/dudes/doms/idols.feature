Feature: Idols
  Idols lists the idols, and the clone that each dom has of them.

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

  Rule: The name of an idol lists the idol, not its clones in the doms

    @roster:benito
    Scenario: An idol name lists only that idol, not its clones in the doms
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

  Rule: A name of another type or of no idol is refused

    @roster:roles
    Scenario: A solo role does not match an idol role
      * > dude solo finch
        | no solo named finch |

    @roster:roles
    Scenario: An unknown idol role fails
      * > dude idol gecko
        | no idol named gecko |
