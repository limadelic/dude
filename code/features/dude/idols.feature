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

  Scenario: An idol full name lists only that idol
    * > dude idol fig.finch
      | fig.finch           |
      | (dev.finch)         |
      | (fig.finch ⑂ sprig) |

  Scenario: Forks of an idol role take the words in either order
    * > dude idol finch forks
      | fig.finch ⑂ sprig  |
      | dev.finch ⑂ mint   |
      | (fig.dash ⑂ spark) |

  Scenario: Forks of an idol role list the forks of every idol with that role
    * > dude forks idol finch
      | fig.finch ⑂ sprig  |
      | dev.finch ⑂ mint   |
      | (fig.dash ⑂ spark) |
      | (oak.finch)        |

  Scenario: Forks of an idol full name list only the forks of that idol
    * > dude forks idol fig.finch
      | fig.finch ⑂ sprig  |
      | (dev.finch ⑂ mint) |
      | (fig.dash ⑂ spark) |

  Scenario: A core role does not match an idol role
    * > dude core finch
      | no core named finch |

  Scenario: An unknown idol role fails
    * > dude idol gecko
      | no idol named gecko |

  Scenario: An unknown idol role in a chain fails
    * > dude forks idol gecko
      | no idol named gecko |

  Scenario: A known idol with no forks lists nothing
    * > dude forks idol sage
      | 0 dudes |
