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

  @roster:removedfree @claude:trusts_fig
  Scenario: -rm dude right after rm brings the dude back as dude
    * > dude rm dude
      | removed: dude |
    * > dude -rm dude
      | back: dude |
    * > cat ~/fig/.claude/dudes/dude/CLAUDE.md
      """
      You are dude.
      """

  @roster:removedfree @claude:trusts_fig
  Scenario: Rm, then new keeps the name dude, and -rm dude brings the removed one back as dude1
    * > cd ~/fig
    * > dude rm dude
      | removed: dude |
    * > dude new
      | made: dude |
    * > dude -rm dude
      | back: dude1 |
    * > cat ~/fig/.claude/dudes/dude/CLAUDE.md
      """
      You are dude.
      """

  @roster:oldremoved @claude:trusts_fig
  Scenario: Rm, then new prints only made, and -rm dude leaves the old removed dude1 alone
    * > cd ~/fig
    * > dude rm dude
      | removed: dude |
    * > dude new
      """
      made: dude
      """
    * > dude -rm dude
      | back: dude2 |
    * > cat ~/fig/.claude/dudes/dude1/CLAUDE.md
      """
      You are dude1.
      """
    * > cat ~/fig/.claude/dudes/dude2/CLAUDE.md
      """
      You are dude.
      """

  @roster:oldsilos @claude:trusts_fig
  Scenario: Rm, then new prints only made, and -rm dude brings the removed dude back as dude2
    * > cd ~/fig
    * > dude ls
      """
        1  dude
      """
    * > dude rm dude
      | removed: dude |
    * > dude new
      """
      made: dude
      """
    * > dude ls
      """
        1  dude
      """
    * > dude -rm dude
      | back: dude2 |
    * > cat ~/fig/.claude/dudes/dude/CLAUDE.md
      """
      You are dude.
      """
