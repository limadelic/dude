@roster:retired
Feature: Rm takes silos out, and -rm brings them back

  Scenario: Rm takes the silo out of the lists
    * > dude silo otter rm
      | removed: otter |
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
