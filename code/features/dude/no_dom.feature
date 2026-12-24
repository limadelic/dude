Feature: A dude with no dom lives in the dude list and runs like any dude

  @roster:nodom
  Scenario: Ls lists the dude with no dom and no heading
    * > dude ls
      | finch |
      | exit 0 |
    * the output has no word "dom"

  @roster:nodomplum
  Scenario: Ls lists the dude with no dom above the doms
    * > dude ls
      | finch |
      | 🎳 plum |
      | otter |
      | exit 0 |
    * the rows come in this order
      | finch |
      | otter |
    * the output has no word "no dom"

  @roster:nodomlive
  Scenario: Ls with no doms lists a live session with no row as a plain list
    * > dude ls
      | wren |
      | exit 0 |
    * the output has no word "dom"

  @roster:nodomwren
  Scenario: Ls with doms keeps the no dom heading for a live session with no row
    * > dude ls
      | ❔ no dom |
      | wren |
      | exit 0 |

  @roster:nodom
  Scenario: Solos lists the dude with no dom
    * > dude solos
      | finch |
      | exit 0 |

  @roster:nodomstopped
  Scenario: On respawns a stopped dude with no dom
    * > dude silo finch on
      | on: finch |
      | exit 0 |
    * these claude calls were made
      | respawn 7f1a2b30 |

  @roster:nodomgone
  Scenario: On resumes a dude with no dom with neither a row in off.json nor a job
    * > dude silo finch on
      | on: finch |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b30-1000-4000-8000-000000001000 |

  @roster:nodom
  Scenario: On after off brings back a dude with no dom from off.json
    * > dude silo finch off
      | off: finch |
      | exit 0 |
    * > dude silo finch on
      | on: finch |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b30 |
      | rm 7f1a2b30 |
      | --bg --name finch --resume 7f1a2b30-1000-4000-8000-000000001000 |

  @roster:nodom
  Scenario: Off stops a dude with no dom and parks it in off.json
    * > dude silo finch off
      | off: finch |
      | exit 0 |
    * the off.json has the silo "finch"
    * these claude calls were made
      | stop 7f1a2b30 |
      | rm 7f1a2b30 |

  @roster:nodom
  Scenario: Rm takes a dude with no dom out and shows it struck
    * > dude silo finch rm
      | removed: finch |
      | exit 0 |
    * > dude ls silo finch
      | ~finch |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b30 |
      | rm 7f1a2b30 |

  @roster:nodom
  Scenario: -rm brings a dude with no dom back
    * > dude silo finch rm
    * > dude silo finch -rm
      | back: finch |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b30 |
      | rm 7f1a2b30 |
      | --bg --name finch --resume 7f1a2b30-1000-4000-8000-000000001000 |

  @roster:nodom
  Scenario: Mv with a new name renames a dude with no dom
    * > dude silo finch mv wren
      | finch is wren now |
      | exit 0 |
    * > dude ls silo wren
      | wren |
      | exit 0 |

  @roster:nodomplum
  Scenario: Mv to a dom gives a dude with no dom that dom
    * > dude silo finch mv plum
      | moved finch: | no dom |
    * > dude dom plum
      | finch |
      | otter |
      | exit 0 |

  @roster:nodom
  Scenario: Color paints a dude with no dom
    * > dude silo finch color green
      | finch | green |
    * > dude ls silo finch
      | finch | green |
