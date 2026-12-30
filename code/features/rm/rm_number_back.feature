Feature: -rm brings back a session that ls rm took off the list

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

  @roster:rmnumber
  Scenario: -rm of a name that is in no list says what it said before
    * > dude gecko -rm
      | no dude named gecko |

  @roster:removedlive
  Scenario: -rm of a name that is struck and off leaves the list as it was
    * > dude ls
      """
        ~1  dude
        2  dude
      """
    * > dude ls rm 2
      | off the list: dude |
    * > dude -rm dude
      | back: dude |
    * > dude ls
      """
        ~1  dude
        2  dude
      """
