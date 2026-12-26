@roster:removedfree
Feature: The name of a removed dude is free, and the removed dude comes back

  Background:
    * > cd ~/fig

  Scenario: Rm dude, then new makes dude and sets the removed one aside as dude1
    * > dude rm dude
      | removed: dude |
    * > dude new
      | made: dude |
    * > dude ls
      | dude |
      | dude1 |
    * > cat ~/fig/.claude/dudes/dude1/CLAUDE.md
      """
      You are dude1.
      """

  Scenario: -rm dude brings the removed dude back as dude1
    * > dude rm dude
      | removed: dude |
    * > dude new
      | made: dude |
    * > dude -rm dude
      | back: dude1 |

  Scenario: A fork of a removed dude moves to dude1
    * > dude rm dude
      | removed: dude |
    * > dude new
      | dude is dude1 now |
      | dude ⑂ feat is dude1 ⑂ feat now |
      | made: dude |
    * > dude forks
      | dude1 ⑂ feat |

  @roster:removedlive
  Scenario: A live session renamed to dude takes the name
    * > dude -rm dude
      """
      dude is dude1 now
      back: dude1
      """

  @roster:removedlive
  Scenario: A live dude named dude shows beside the removed one
    * > dude ls
      """
        ~dude
        dude
      """

  @roster:removedlive
  Scenario: Off reaches the live dude named dude
    * > dude off dude
      """
      dude is dude1 now
      off: dude
      """

  @roster:removedlive
  Scenario: Rm reaches the live dude named dude
    * > dude rm dude
      """
      dude is dude1 now
      removed: dude
      """

  @roster:removedmv
  Scenario: A live dude with the name of a removed one gets a new name
    * > dude dude mv quill
      """
      dude is dude2 now
      dude is quill now
      """
    * > dude ls
      """
        ~dude2
        quill
      """
    * > cat ~/fig/.claude/dudes/dude1/CLAUDE.local.md
      """
      - riley: the rug ties the room
      """
