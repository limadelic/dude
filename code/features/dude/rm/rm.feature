@roster:retired
Feature: Rm takes dudes out, and -rm brings them back

  Scenario: rm shows the dude struck
    * > dude otter rm
      | removed: otter |
    * > dude ls otter
      | ~otter |
    * > dude dom plum
      | ~otter |
      | heron |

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

  Scenario: Ls shows the dude the same before rm and after -rm
    * > dude ls otter
      """
      🎳 plum
        otter
      """
    * > dude otter rm
      | removed: otter |
    * > dude ls otter
      | ~otter |
    * > dude otter -rm
      | back: otter |
    * > dude ls otter
      """
      🎳 plum
        otter
      """

  Scenario: A dude that does not stop fails and shows struck
    * > dude gull rm
      | failed: gull: Could not stop gull |
    * > dude dom plum
      | ~gull |
      | heron |

  @claude:stuck
  Scenario: -rm of a dude that does not come up keeps its row
    * > dude otter rm
      | removed: otter |
    * > dude otter -rm
      | failed: otter: not live after 60 s, state no session |
    * > dude ls otter
      """
      🎳 plum
        otter
      """

  @roster:busy
  Scenario: Rm does not take out a busy dude
    * > dude heron rm
      | failed: heron: busy, try again when the work is done |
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
      | ~elm |
      | ~elm.fern |
      | heron |

  Scenario: Rm after a dom shows the dom struck in every list
    * > dude dom elm rm
      | removed: 🌳 elm |
      | removed: elm |
      | removed: elm.fern |
    * > dude ls
      | ~🌳 elm |
      | ~elm |
      | ~elm.fern |
      | heron |
    * > dude doms
      """
      🎳 plum 6
      ~🌳 elm  2
      """
    * > dude dom elm
      | ~🌳 elm |
      | ~elm |
      | ~elm.fern |

  Scenario: A dom that is not in the roster is unknown
    * > dude dom gecko
      | failed: unknown dom: gecko |

  Scenario: -rm on the dom brings its dudes back on
    * > dude dom elm rm
      | removed: 🌳 elm |
      | removed: elm |
      | removed: elm.fern |
    * > dude dom elm -rm
      | back: 🌳 elm |
    * > dude ls
      """
      🎳 plum
        plum
        gull
        heron
        heron ⑂ dew
        heron ⑂ mist
        otter
      🌳 elm
        elm
        elm.fern
      """

  Scenario: Rm of a dude leaves the neighbour whose name it contains plain
    * > dude elm.fern rm
      | removed: elm.fern |
    * > dude ls
      """
      🎳 plum
        plum
        gull
        heron
        heron ⑂ dew
        heron ⑂ mist
        otter
      🌳 elm
        elm
        ~elm.fern
      """

  Scenario: Rm with an unknown name fails
    * > dude gecko rm
      | failed: no dude named gecko |

  Scenario Outline: Rm refuses a set that is everybody and takes nothing out
    * > dude <words>
      | failed: that means more than one dude: name one |
    * > dude ls otter
      """
      🎳 plum
        otter
      """

    Examples:
      | words          |
      | ls rm          |
      | rm ls          |
      | ls rm 1        |
      | * rm           |
      | rm *           |
      | ls -*finch* rm |

  Scenario Outline: Restore refuses a set that is everybody and brings nothing back
    * > dude otter rm
      | removed: otter |
    * > dude <words>
      | failed: that means more than one dude: name one |
    * > dude ls otter
      | ~otter |

    Examples:
      | words           |
      | -rm ls          |
      | ls -rm          |
      | -rm *           |
      | * -rm           |
      | ls -*otter* -rm |
      | ls -color -rm   |
