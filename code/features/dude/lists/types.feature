@roster:types
Feature: Dude types

  Scenario: Cores list the core dudes and their forks
    * > dude cores
      | 🌳 oak |
      | oak |
      | oak ⑂ bloom |
      | oak ⑂ sprout |

  Scenario: Solos list only the solo dudes
    * > dude solos
      | moss |
      | fern |

  Scenario: Idols list the idol dudes and their forks
    * > dude idols
      | pine |
      | cedar |
      | cedar ⑂ birch |
      | cedar ⑂ fir |

  Scenario: Forks list the fork rows of every type
    * > dude forks
      | 🌳 oak |
      | oak ⑂ bloom |
      | oak ⑂ sprout |
      | ~oak ⑂ thorn |
      | pine |
      | cedar ⑂ birch |
      | cedar ⑂ fir |

  Scenario: Forks of idols list only the idol forks
    * > dude forks idols
      | pine |
      | cedar ⑂ birch |
      | cedar ⑂ fir |

  Scenario: Forks of cores list only the core forks
    * > dude forks cores
      | 🌳 oak |
      | oak ⑂ bloom |
      | oak ⑂ sprout |
      | ~oak ⑂ thorn |

  Scenario: Gone forks stay out of the dudes list
    * > dude ls
      | 🌳 oak |
      | oak |
      | oak ⑂ bloom |
      | oak ⑂ sprout |
      | moss |
      | fern |
      | pine |
      | cedar |
      | cedar ⑂ birch |
      | cedar ⑂ fir |

  Scenario: A core name lists only that core
    * > dude core oak
      | 🌳 oak |
      | oak |

  Scenario: A fork name lists only that fork
    * > dude fork oak ⑂ sprout
      | 🌳 oak |
      | oak ⑂ sprout |

  Scenario: A core name of another type fails
    * > dude core fern
      | no core named fern |

  Scenario: A gone fork is found by its full name and shows struck
    * > dude fork oak ⑂ thorn
      | 🌳 oak |
      | ~oak ⑂ thorn |

  Scenario: A minus with a gone fork takes it out
    * > dude forks -fork thorn
      | 🌳 oak |
      | oak ⑂ bloom |
      | oak ⑂ sprout |
      | pine |
      | cedar ⑂ birch |
      | cedar ⑂ fir |

  Scenario: Forks of a core name list only that core's forks
    * > dude forks core oak
      | 🌳 oak |
      | oak ⑂ bloom |
      | oak ⑂ sprout |
      | ~oak ⑂ thorn |

  Scenario: A solo name in a dom lists that solo
    * > dude dom moss solo fern
      | moss |
      | fern |
