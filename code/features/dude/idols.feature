@roster:roles
Feature: Dude idols by name or role

  Scenario: An idol role lists every idol with that role
    * > dude idol finch
      | fig.finch           |
      | dev.finch           |
      | (fig.finch ⑂ sprig) |
      | (dev.finch ⑂ mint)  |
      | (fig.dash)          |
      | (oak.finch)         |
      | exit 0              |

  Scenario: An idol full name lists only that idol
    * > dude idol fig.finch
      | fig.finch           |
      | (dev.finch)         |
      | (fig.finch ⑂ sprig) |
      | exit 0              |

  Scenario: Forks of an idol role take the words in either order
    * > dude idol finch forks
      | fig.finch ⑂ sprig  |
      | dev.finch ⑂ mint   |
      | (fig.dash ⑂ spark) |
      | exit 0             |

  Scenario: Forks of an idol role list the forks of every idol with that role
    * > dude forks idol finch
      | fig.finch ⑂ sprig  |
      | dev.finch ⑂ mint   |
      | (fig.dash ⑂ spark) |
      | (oak.finch)        |
      | exit 0             |

  Scenario: Forks of an idol full name list only the forks of that idol
    * > dude forks idol fig.finch
      | fig.finch ⑂ sprig  |
      | (dev.finch ⑂ mint) |
      | (fig.dash ⑂ spark) |
      | exit 0             |

  Scenario: A core role does not match an idol role
    * > dude core finch
      | no core named finch |
      | exit 1              |

  Scenario: An unknown idol role fails
    * > dude idol gecko
      | no idol named gecko |
      | exit 1              |

  Scenario: An unknown idol role in a chain fails
    * > dude forks idol gecko
      | no idol named gecko |
      | exit 1              |

  Scenario: A known idol with no forks lists nothing
    * > dude forks idol sage
      | 0 silos |
      | exit 0  |
