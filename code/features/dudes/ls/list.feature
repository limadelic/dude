Feature: List

  Rule: A bare ls numbers each dude under its dom

    @roster:finches
    Scenario: A bare ls numbers each dude across the doms
      * > dude ls
        | 🎳 plum       |
        | 1  plum       |
        | 2  plum.finch |
        | 3  otter      |
        | 🔴 fig        |
        | 4  fig        |
        | 5  fig.finch  |
        | 6  fig.heron  |

  Rule: Ls with a name has no numbers

    @roster:finches
    Scenario: Ls with a name has no numbers
      * > dude ls otter
        | 🎳 plum |
        | otter   |

  Rule: A glob keeps its dudes under their doms

    @roster:finches
    Scenario: A glob keeps the finch dudes under their doms
      * > dude ls *finch
        | 🎳 plum     |
        | plum.finch |
        | 🔴 fig      |
        | fig.finch  |

  Rule: A dude with no dom stands last, under no dom

    @roster:nodomboth @off:heron
    Scenario: Ls lists the dudes with no dom under the no dom heading, last
      * > dude ls
        """
        🎳 plum
          1  otter
        ❔ no dom
          2  finch
          3  heron
        """

    @roster:nodomwren
    Scenario: Ls with doms keeps the no dom heading for a live session with no row
      * > dude ls
        """
        ❔ no dom
          1  wren
        """

  Rule: With no doms the list has no heading

    @roster:nodom
    Scenario: Ls lists the dude with no dom and no heading
      * > dude ls
        """
          1  finch
        """

    @roster:nodomlive
    Scenario: Ls with no doms lists a live session with no row as a plain list
      * > dude ls
        """
          1  wren
        """

  Rule: A filter with no match says 0 dudes

    @roster:finches
    Scenario: A filter with no match says 0 dudes
      * > dude ls *gecko*
        | 0 dudes |

  Rule: With no dude at all ls says how to start

    @roster:none
    Scenario: Ls with no dude at all says to start with yolo
      * > dude ls
        | no dudes yet, start with: dude yolo |

    @roster:none @settings:yes
    Scenario: Ls with no dude and the yes says to make one
      * > dude ls
        | no dudes yet, make one with: dude new |

  Rule: A name that is no dude is refused

    @roster:finches
    Scenario: A name that is no dude is refused
      * > dude ls gecko
        | no dude named gecko |

  Rule: A closed folder says what to type to open it

    @roster:finches
    Scenario: A closed ~/.claude says what to type, and that opens it
      * > chmod u-rwx ~/.claude
      * > dude ls
        | no access to ~/.claude, type: chmod u+rwX |
      * > chmod u+rwX ~/.claude
      * > dude ls
        | 🎳 plum |
        | 1  plum |
