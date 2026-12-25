Feature: The word silo is a dude name like any other

  @roster:freenew
  Scenario: New silo makes a dude named silo
    Given in the folder "fig"
    * > dude new silo
      | made: silo |

  @roster:freenew
  Scenario: A dude named silo takes off
    Given in the folder "fig"
    * > dude new silo
    * > dude silo off
      | off: silo |

  @roster:freenew
  Scenario: A dude named silo takes a message
    Given in the folder "fig"
    * > dude new silo
    * > dude silo message hi
      | silo: message hi |

  @roster:figforks
  Scenario: A dude takes the name silo by move
    Given in the folder "fig"
    * > dude otter mv silo
      | otter is silo now |

  @roster:freenew
  Scenario: A dude named silo is removed
    Given in the folder "fig"
    * > dude new silo
    * > dude silo rm
      | removed: silo |

  @roster:freenew
  Scenario: The word silo with no dude is a name that is not there
    Given in the folder "fig"
    * > dude silo otter
      | Usage |
