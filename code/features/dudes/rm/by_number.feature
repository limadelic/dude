Feature: By number

  Rule: Ls rm N takes out the row of that number

    @roster:rmnumber
    Scenario: Ls rm 2 takes a plain session off the list and it stays off
      * > dude ls
        | 🎳 plum                   |
        | 1  plum                   |
        | 2  Maple attic disk full  |
        | 3  otter                  |
        | 4  otter ⑂ feat           |
      * > dude ls rm 2
        | off the list: Maple attic disk full |
      * > dude ls
        | 🎳 plum         |
        | 1  plum         |
        | 2  otter        |
        | 3  otter ⑂ feat |

    @roster:offonly
    Scenario: Ls rm 1 takes a plain session off the list with no roster
      * > dude ls
        | 1  Maple attic disk full |
        | 2  crow                  |
      * > dude ls rm 1
        | off the list: Maple attic disk full |
      * > dude ls
        | 1  crow |

    @roster:rmnumber
    Scenario: Ls rm 1 takes out plum and no other dude
      * > dude ls rm 1
        """
        removed: plum
        """
      * > dude ls
        """
        🎳 plum
          1  Maple attic disk full
          2  otter
          3  otter ⑂ feat
        """

    @roster:rmnumber
    Scenario: Ls rm 4 takes out a fork of the list, whole output
      * > dude ls rm 4
        """
        removed: otter ⑂ feat
        """
      * > dude ls
        """
        🎳 plum
          1  plum
          2  Maple attic disk full
          3  otter
        """

    @roster:rmnumber
    Scenario: Ls rm 2 takes a session with a space off the list, whole output
      * > dude ls rm 2
        """
        off the list: Maple attic disk full
        """
      * > dude ls
        """
        🎳 plum
          1  plum
          2  otter
          3  otter ⑂ feat
        """

    @roster:removedlive
    Scenario: Ls rm 1 takes the only dude off the list and no dude is left
      * > dude ls
        """
          1  dude
        """
      * > dude ls rm 1
        """
        off the list: dude
        """
      * > dude ls
        | no dudes yet, start with: dude yolo |

  Rule: Ls rm with more numbers takes out each row

    @roster:rmnumber
    Scenario: Ls rm 1 3 with Maple left between, whole output
      * > dude ls rm 1 3
        """
        removed: plum
        removed: otter
        """
      * > dude ls
        """
        🎳 plum
          1  Maple attic disk full
          2  otter ⑂ feat
        """

    @roster:rmtwin
    Scenario: Ls rm 1 2 takes out both open sessions with one title
      * > dude ls
        | 1  crow |
        | 2  crow |
      * > dude ls rm 1 2
        | off the list: crow |
        | off the list: crow |
      * > dude ls
        | no dudes yet, start with: dude yolo |

  Rule: A number typed two times counts one time

    @roster:rmnumber
    Scenario: Ls rm 2 2 takes one row out, the same number counts one time
      * > dude ls rm 2 2
        | off the list: Maple attic disk full |
      * > dude ls
        | 🎳 plum         |
        | 1  plum         |
        | 2  otter        |
        | 3  otter ⑂ feat |

  Rule: -rm brings back a session that ls rm took off

    @roster:rmnumber
    Scenario: Ls rm 2 then -rm of its name shows the session on the list again
      * > dude ls rm 2
        | off the list: Maple attic disk full |
      * > dude "Maple attic disk full" -rm
        | back: Maple attic disk full |
      * > dude ls
        """
        🎳 plum
          1  plum
          2  Maple attic disk full
          3  otter
          4  otter ⑂ feat
        """

    @roster:rmnumber
    Scenario: Ls rm 2 then -rm of a one word name shows the session on the list again
      * > dude ls rm 2
        | off the list: Maple attic disk full |
      * > dude -rm "Maple attic disk full"
        | back: Maple attic disk full |

    @roster:removedlive
    Scenario: -rm of a name that is off the list leaves the list as it was
      * > dude ls
        """
          1  dude
        """
      * > dude ls rm 1
        | off the list: dude |
      * > dude -rm dude
        | back: dude |
      * > dude ls
        """
          1  dude
        """

  Rule: A number that is no row takes nothing out

    @roster:rmnumber
    Scenario: Ls rm 2 9 takes nothing out when one number is not a row
      * > dude ls rm 2 9
        | no dude 9 |
      * > dude ls
        | 🎳 plum                   |
        | 1  plum                   |
        | 2  Maple attic disk full  |
        | 3  otter                  |
        | 4  otter ⑂ feat           |

    @roster:rmnumber
    Scenario: Ls rm 9 names no row and takes nothing out
      * > dude ls rm 9
        | no dude 9 |
      * > dude ls otter
        | 🎳 plum |
        | otter   |

    @roster:removedlive
    Scenario: Ls rm 2 on a missing row says no dude 2 and the dude stays
      * > dude ls rm 2
        """
        no dude 2
        """
      * > dude ls
        """
          1  dude
        """

  Rule: -rm of a name in no list is refused

    @roster:rmnumber
    Scenario: -rm of a name that is in no list says what it said before
      * > dude gecko -rm
        | no dude named gecko |
