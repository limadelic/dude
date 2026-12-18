@roster:types
Feature: Dude types

  Scenario: Cores list only the core silos
    * > dude cores
      | oak |
      | (fern) |
      | (cedar) |
      | (oak ⑂ sprout) |
      | exit 0 |

  Scenario: Solos list only the solo silos
    * > dude solos
      | fern |
      | (oak) |
      | (cedar) |
      | (oak ⑂ sprout) |
      | exit 0 |

  Scenario: Idols list only the idol silos
    * > dude idols
      | cedar |
      | (oak) |
      | (fern) |
      | (oak ⑂ sprout) |
      | exit 0 |

  Scenario: Forks list only the live fork rows
    * > dude forks
      | oak ⑂ sprout |
      | oak ⑂ bloom |
      | (fern) |
      | (cedar) |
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

  Scenario: A gone fork named alone fails
    * > dude fork oak ⑂ thorn
      | no fork named oak ⑂ thorn |
      | exit 1 |

  Scenario: Gone forks stay out of the dons list
    * > dude dons
      | (oak ⑂ thorn) |
      | exit 0 |
