@roster:types
Feature: Dude types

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

  Scenario: A fork name lists only that fork
    * > dude fork oak ⑂ sprout
      | 🌳 oak |
      | oak ⑂ sprout |

  Scenario: A solo name of another type fails
    * > dude solo oak
      | no solo named oak |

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

  Scenario: A solo name in a dom lists that solo
    * > dude dom moss solo fern
      | moss |
      | fern |

  @roster:busy
  Scenario: A solo name lists only that solo
    * > dude solo otter
      """
      🎳 plum
        otter
      """

  @roster:figforks
  Scenario: Forks of a dude list only that dude's forks
    * > dude otter forks
      """
      🔴 fig
        otter ⑂ feat
      """

  @roster:figforks
  Scenario: Forks of a solo name list only that solo's forks
    * > dude forks solo otter
      """
      🔴 fig
        otter ⑂ feat
      """
