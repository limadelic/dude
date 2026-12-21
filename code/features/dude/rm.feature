@roster:retired
Feature: Rm takes silos out, and -rm brings them back

  Scenario: rm shows the silo struck
    * > dude silo otter rm
      | removed: otter |
      | exit 0 |
    * > dude silos silo otter
      | ~otter |
      | exit 0 |
    * > dude dom plum
      | (otter) |
      | heron |

  Scenario: -rm brings the silo back
    * > dude silo otter rm
    * > dude silo otter -rm
      | back: otter |
      | exit 0 |
    * > dude dom plum
      | otter |

  Scenario: Rm stops the silo and -rm resumes it by its session
    * > dude silo otter rm
    * > dude silo otter -rm
      | back: otter |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b01 |
      | rm 7f1a2b01 |
      | --bg --name otter --resume 7f1a2b01-1000-4000-8000-000000001000 |

  Scenario: A silo that does not stop fails and is out of the lists
    * > dude silo gull rm
      | failed: |
      | exit 1 |
    * > dude dom plum
      | (gull) |
      | heron |

  Scenario: Rm takes out each silo of the set
    * > dude forks rm
      | removed: heron ⑂ dew |
      | removed: heron ⑂ mist |
      | exit 0 |
    * > dude dom plum
      | heron |
      | (dew) |
      | (mist) |

  Scenario: Rm after a dom takes out the silos of that dom
    * > dude dom elm rm
      | removed: elm.fern |
      | exit 0 |
    * > dude silos
      | (elm.fern) |
      | heron |

  Scenario: An unknown name fails
    * > dude silo gecko rm
      | no silo named gecko |
      | exit 1 |
