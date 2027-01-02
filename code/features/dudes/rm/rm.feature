@roster:retired
Feature: Rm takes dudes out, and -rm brings them back

  Scenario: rm shows the dude struck
    * > dude otter rm
      | removed: otter |
    * > dude ls otter
      | otter is removed, bring it back with: dude otter on |
    * > dude dom plum
      """
      🎳 plum
        plum
        gull
        heron
        heron ⑂ dew
        heron ⑂ mist
      """

  Scenario: -rm brings the dude back
    * > dude otter rm
      | removed: otter |
    * > dude otter -rm
      | back: otter |
    * > dude dom plum
      """
      🎳 plum
        plum
        gull
        heron
        heron ⑂ dew
        heron ⑂ mist
        otter
      """

  @roster:pipless
  Scenario: -rm of a removed dude with no session says so and keeps it removed
    * > dude pip -rm
      """
      pip has no session to bring back
      """
    * > dude ls
      """
      no dudes yet, start with: dude yolo
      """

  @roster:pipless
  Scenario: -rm of a live dude with a removed row says it is on already
    * > dude new pip
      | made: pip |
    * > dude pip -rm
      | pip is on already |

  @roster:pipless
  Scenario: -rm of an off dude with a removed row says it is off
    * > dude new pip
      | made: pip |
    * > dude pip off
      | off: pip |
    * > dude pip -rm
      | pip is off |
    * > dude ls
      | pip |

  Scenario: Ls shows the dude the same before rm and after -rm
    * > dude ls otter
      """
      🎳 plum
        otter
      """
    * > dude otter rm
      | removed: otter |
    * > dude ls otter
      | otter is removed, bring it back with: dude otter on |
    * > dude otter -rm
      | back: otter |
    * > dude ls otter
      """
      🎳 plum
        otter
      """

  Scenario: A dude that does not stop fails and shows as a normal row
    * > dude gull rm
      | gull: Could not stop gull |
    * > dude dom plum
      | gull |
      | heron |

  @claude:stuck
  Scenario: -rm of a dude that does not come up keeps its row
    * > dude otter rm
      | removed: otter |
    * > dude otter -rm
      | otter: not live after 60 s, state no session |
    * > dude ls otter
      """
      🎳 plum
        otter
      """

  @roster:busy
  Scenario: Rm does not take out a busy dude
    * > dude heron rm
      | heron is busy, try again when the work is done |
    * > dude dom plum
      """
      🎳 plum
        plum
        gull
        heron
        heron ⑂ dew
        heron ⑂ mist
        otter
      """

  Scenario: Rm takes out each dude of the set
    * > dude forks rm
      """
      removed: heron ⑂ dew
      removed: heron ⑂ mist
      """
    * > dude dom plum
      """
      🎳 plum
        plum
        gull
        heron
        otter
      """

  @roster:empty
  Scenario: Removing one dude leaves the other one on
    * > dude new
      | made: dude |
    * > dude new walter
      | made: walter |
    * > dude rm walter
      | removed: walter |
    * > dude off
      | off: dude |

  Scenario: Rm after a dom shows the dudes of that dom struck
    * > dude dom elm rm
      | removed: elm.fern |
    * > dude ls
      | 3  heron     |

  Scenario: Rm after a dom shows the dom struck in every list
    * > dude dom elm rm
      | removed: 🌳 elm    |
      | removed: elm      |
      | removed: elm.fern |
    * > dude ls
      | 3  heron     |
    * > dude doms
      """
      🎳 plum 6
      ~🌳 elm  0
      """
    * > dude dom elm
      | unknown dom: elm |

  Scenario: A dom that is not in the roster is unknown
    * > dude dom gecko
      | unknown dom: gecko |

  Scenario: -rm on the dom brings its dudes back on
    * > dude dom elm rm
      | removed: 🌳 elm    |
      | removed: elm      |
      | removed: elm.fern |
    * > dude dom elm -rm
      | back: 🌳 elm |
    * > dude ls
      """
      🎳 plum
        1  plum
        2  gull
        3  heron
        4  heron ⑂ dew
        5  heron ⑂ mist
        6  otter
      🌳 elm
        7  elm
        8  elm.fern
      """

  Scenario: Rm of a dude leaves the neighbour whose name it contains plain
    * > dude elm.fern rm
      | removed: elm.fern |
    * > dude ls
      """
      🎳 plum
        1  plum
        2  gull
        3  heron
        4  heron ⑂ dew
        5  heron ⑂ mist
        6  otter
      🌳 elm
        7  elm
      """

  Scenario: Rm with an unknown name fails
    * > dude gecko rm
      | no dude named gecko |

  Scenario Outline: Rm refuses a set that is everybody and takes nothing out
    * > dude <words>
      | <output> |
    * > dude ls otter
      """
      🎳 plum
        otter
      """

    Examples:
      | words          | output                                     |
      | ls rm          | that means more than one dude: name one    |
      | rm ls          | that means more than one dude: name one    |
      | * rm           | that means more than one dude: name one    |
      | rm *           | that means more than one dude: name one    |
      | ls -*finch* rm | that means more than one dude: name one    |
      | ls otter rm 1  | Usage: dude FILTERS [COMMAND]              |
      | rm ls 1        | Usage: dude FILTERS [COMMAND]              |

  Scenario Outline: Restore refuses a set that is everybody and brings nothing back
    * > dude otter rm
      | removed: otter |
    * > dude <words>
      | that means more than one dude: name one |
    * > dude ls otter
      | otter is removed, bring it back with: dude otter on |

    Examples:
      | words           |
      | -rm ls          |
      | ls -rm          |
      | -rm *           |
      | * -rm           |
      | ls -*otter* -rm |
      | ls -color -rm   |

