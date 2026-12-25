@roster:types
Feature: Dude types

  Scenario: Cores list the core dudes and their forks
    * > dude cores
      | oak |
      | (fern) |
      | (cedar) |
      | oak ⑂ sprout |
      | oak ⑂ bloom |

  Scenario: Solos list only the solo dudes
    * > dude solos
      | fern |
      | (oak) |
      | (cedar) |
      | (oak ⑂ sprout) |

  Scenario: Idols list the idol dudes and their forks
    * > dude idols
      | cedar |
      | cedar ⑂ birch |
      | cedar ⑂ fir |
      | (oak) |
      | (fern) |
      | (oak ⑂ sprout) |

  Scenario: Forks list the fork rows of every type
    * > dude forks
      | oak ⑂ sprout |
      | oak ⑂ bloom |
      | cedar ⑂ birch |
      | cedar ⑂ fir |
      | (fern) |

  Scenario: Forks of idols list only the idol forks
    * > dude forks idols
      | cedar ⑂ birch |
      | cedar ⑂ fir |
      | (oak ⑂ sprout) |
      | (oak ⑂ bloom) |

  Scenario: Idols with forks list only the idol forks
    * > dude idols forks
      | cedar ⑂ birch |
      | cedar ⑂ fir |
      | (oak ⑂ sprout) |
      | (oak ⑂ bloom) |

  Scenario: Forks of cores list only the core forks
    * > dude forks cores
      | oak ⑂ sprout |
      | oak ⑂ bloom |
      | (cedar ⑂ birch) |
      | (cedar ⑂ fir) |

  Scenario: Cores with forks list only the core forks
    * > dude cores forks
      | oak ⑂ sprout |
      | oak ⑂ bloom |
      | (cedar ⑂ birch) |
      | (cedar ⑂ fir) |

  Scenario: Gone forks list struck in the forks list
    * > dude forks
      | ~oak ⑂ thorn |

  Scenario: Gone forks list struck in a dom forks list
    * > dude dom oak forks
      | ~oak ⑂ thorn |

  Scenario: Gone forks stay out of the dudes list
    * > dude ls
      | (oak ⑂ thorn) |

  Scenario: Gone forks stay out of a dom list
    * > dude dom oak
      | (oak ⑂ thorn) |

  Scenario: A core name lists only that core
    * > dude core oak
      | oak |
      | (fern) |
      | (cedar) |
      | (oak ⑂ sprout) |

  Scenario: A fork name lists only that fork
    * > dude fork oak ⑂ sprout
      | oak ⑂ sprout |
      | (fern) |
      | (oak ⑂ bloom) |

  Scenario: A core name of another type fails
    * > dude core fern
      | no core named fern |

  Scenario: An unknown idol name fails
    * > dude idol nobody
      | no idol named nobody |

  Scenario: A gone fork is found by its full name and shows struck
    * > dude fork oak ⑂ thorn
      | ~oak ⑂ thorn |
      | (oak ⑂ sprout) |

  Scenario: A gone fork is found by its suffix and shows struck
    * > dude fork thorn
      | ~oak ⑂ thorn |
      | (oak ⑂ sprout) |

  Scenario: A minus with a gone fork takes it out
    * > dude forks -fork thorn
      | oak ⑂ sprout |
      | cedar ⑂ birch |
      | (oak ⑂ thorn) |

  Scenario: Forks of a core name list only that core's forks
    * > dude forks core oak
      | oak ⑂ sprout |
      | oak ⑂ bloom |
      | (cedar ⑂ birch) |
      | (fern) |

  Scenario: Forks of a core name take the words in either order
    * > dude core oak forks
      | oak ⑂ sprout |
      | oak ⑂ bloom |
      | ~oak ⑂ thorn |
      | (cedar ⑂ birch) |

  Scenario: A solo name in a dom lists the one row
    * > dude dom moss solo fern
      | fern |
      | (oak) |

  Scenario: A fork name in a chain lists only that fork
    * > dude ls fork oak ⑂ sprout
      | oak ⑂ sprout |
      | (oak ⑂ bloom) |
      | (fern) |

  Scenario: An unknown core name in a chain fails
    * > dude forks core gecko
      | no core named gecko |

  Scenario: An unknown solo name in a chain fails
    * > dude ls solo gecko
      | no solo named gecko |

  Scenario: An unknown fork name in a chain fails
    * > dude ls fork gecko
      | no fork named gecko |

  Scenario: Gone forks stay out of the dons list
    * > dude dons
      | (oak ⑂ thorn) |
