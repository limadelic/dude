@roster:roles
Feature: Dude idols by name or role

  Scenario: An idol role lists every idol with that role
    * > dude idol kent
      | rec.kent |
      | dev.kent |
      | (rec.kent ⑂ sprig) |
      | (dev.kent ⑂ mint) |
      | (rec.dash) |
      | (oak.kent) |
      | exit 0 |

  Scenario: An idol full name lists only that idol
    * > dude idol rec.kent
      | rec.kent |
      | (dev.kent) |
      | (rec.kent ⑂ sprig) |
      | exit 0 |

  Scenario: Forks of an idol role take the words in either order
    * > dude idol kent forks
      | rec.kent ⑂ sprig |
      | dev.kent ⑂ mint |
      | (rec.dash ⑂ spark) |
      | exit 0 |

  Scenario: Forks of an idol role list the forks of every idol with that role
    * > dude forks idol kent
      | rec.kent ⑂ sprig |
      | dev.kent ⑂ mint |
      | (rec.dash ⑂ spark) |
      | (oak.kent) |
      | exit 0 |

  Scenario: Forks of an idol full name list only the forks of that idol
    * > dude forks idol rec.kent
      | rec.kent ⑂ sprig |
      | (dev.kent ⑂ mint) |
      | (rec.dash ⑂ spark) |
      | exit 0 |

  Scenario: A core role does not match an idol role
    * > dude core kent
      | no core named kent |
      | exit 1 |

  Scenario: An unknown idol role fails
    * > dude idol gecko
      | no idol named gecko |
      | exit 1 |

  Scenario: An unknown idol role in a chain fails
    * > dude forks idol gecko
      | no idol named gecko |
      | exit 1 |

  Scenario: A known idol with no forks lists nothing
    * > dude forks idol sage
      | 0 silos |
      | exit 0 |
