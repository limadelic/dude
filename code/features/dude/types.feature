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

  Scenario: A core name lists only that core
    * > dude core oak
      | oak |
      | (fern) |
      | (cedar) |
      | exit 0 |

  Scenario: A fork name lists only that fork
    * > dude fork oak ⑂ sprout
      | oak ⑂ sprout |
      | (fern) |
      | exit 0 |

  Scenario: A core name of another type fails
    * > dude core fern
      | exit 1 |

  Scenario: An unknown idol name fails
    * > dude idol nobody
      | exit 1 |
