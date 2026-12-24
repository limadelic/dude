@roster:types
Feature: Dude types

  Scenario: Cores list the core silos and their forks
    * > dude cores
      | oak |
      | (fern) |
      | (cedar) |
      | oak ⑂ sprout |
      | oak ⑂ bloom |
      | exit 0 |

  Scenario: Solos list only the solo silos
    * > dude solos
      | fern |
      | (oak) |
      | (cedar) |
      | (oak ⑂ sprout) |
      | exit 0 |

  Scenario: Idols list the idol silos and their forks
    * > dude idols
      | cedar |
      | cedar ⑂ birch |
      | cedar ⑂ fir |
      | (oak) |
      | (fern) |
      | (oak ⑂ sprout) |
      | exit 0 |

  Scenario: Forks list the fork rows of every type
    * > dude forks
      | oak ⑂ sprout |
      | oak ⑂ bloom |
      | cedar ⑂ birch |
      | cedar ⑂ fir |
      | (fern) |
      | exit 0 |

  Scenario: Forks of idols list only the idol forks
    * > dude forks idols
      | cedar ⑂ birch |
      | cedar ⑂ fir |
      | (oak ⑂ sprout) |
      | (oak ⑂ bloom) |
      | exit 0 |

  Scenario: Idols with forks list only the idol forks
    * > dude idols forks
      | cedar ⑂ birch |
      | cedar ⑂ fir |
      | (oak ⑂ sprout) |
      | (oak ⑂ bloom) |
      | exit 0 |

  Scenario: Forks of cores list only the core forks
    * > dude forks cores
      | oak ⑂ sprout |
      | oak ⑂ bloom |
      | (cedar ⑂ birch) |
      | (cedar ⑂ fir) |
      | exit 0 |

  Scenario: Cores with forks list only the core forks
    * > dude cores forks
      | oak ⑂ sprout |
      | oak ⑂ bloom |
      | (cedar ⑂ birch) |
      | (cedar ⑂ fir) |
      | exit 0 |

  Scenario: Gone forks list struck in the forks list
    * > dude forks
      | ~oak ⑂ thorn |
      | exit 0 |

  Scenario: Gone forks list struck in a dom forks list
    * > dude dom oak forks
      | ~oak ⑂ thorn |
      | exit 0 |

  Scenario: Gone forks stay out of the silos list
    * > dude silos
      | (oak ⑂ thorn) |
      | exit 0 |

  Scenario: Gone forks stay out of a dom list
    * > dude dom oak
      | (oak ⑂ thorn) |
      | exit 0 |

  Scenario: A core name lists only that core
    * > dude core oak
      | oak |
      | (fern) |
      | (cedar) |
      | (oak ⑂ sprout) |
      | exit 0 |

  Scenario: A fork name lists only that fork
    * > dude fork oak ⑂ sprout
      | oak ⑂ sprout |
      | (fern) |
      | (oak ⑂ bloom) |
      | exit 0 |

  Scenario: A core name of another type fails
    * > dude core fern
      | no core named fern |
      | exit 1 |

  Scenario: An unknown idol name fails
    * > dude idol nobody
      | no idol named nobody |
      | exit 1 |

  Scenario: A gone fork is found by its full name and shows struck
    * > dude fork oak ⑂ thorn
      | ~oak ⑂ thorn |
      | (oak ⑂ sprout) |
      | exit 0 |

  Scenario: A gone fork is found by its suffix and shows struck
    * > dude fork thorn
      | ~oak ⑂ thorn |
      | (oak ⑂ sprout) |
      | exit 0 |

  Scenario: A minus with a gone fork takes it out
    * > dude forks -fork thorn
      | oak ⑂ sprout |
      | cedar ⑂ birch |
      | (oak ⑂ thorn) |
      | exit 0 |

  Scenario: Forks of a core name list only that core's forks
    * > dude forks core oak
      | oak ⑂ sprout |
      | oak ⑂ bloom |
      | (cedar ⑂ birch) |
      | (fern) |
      | exit 0 |

  Scenario: Forks of a core name take the words in either order
    * > dude core oak forks
      | oak ⑂ sprout |
      | oak ⑂ bloom |
      | ~oak ⑂ thorn |
      | (cedar ⑂ birch) |
      | exit 0 |

  Scenario: A solo name in a dom lists the one row
    * > dude dom moss solo fern
      | fern |
      | (oak) |
      | exit 0 |

  Scenario: A fork name in a chain lists only that fork
    * > dude silos fork oak ⑂ sprout
      | oak ⑂ sprout |
      | (oak ⑂ bloom) |
      | (fern) |
      | exit 0 |

  Scenario: An unknown core name in a chain fails
    * > dude forks core gecko
      | no core named gecko |
      | exit 1 |

  Scenario: An unknown solo name in a chain fails
    * > dude silos solo gecko
      | no solo named gecko |
      | exit 1 |

  Scenario: An unknown fork name in a chain fails
    * > dude silos fork gecko
      | no fork named gecko |
      | exit 1 |

  Scenario: Gone forks stay out of the dons list
    * > dude dons
      | (oak ⑂ thorn) |
      | exit 0 |
