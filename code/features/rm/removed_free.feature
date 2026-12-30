@roster:removedfree @claude:trusts_fig
Feature: The name of a removed dude is free, and the removed dude comes back

  Scenario: Rm dude, then new makes dude
    * > dude rm dude
      | removed: dude |
    * > dude new
      | made: dude |
    * > dude ls
      | dude |
    * > cat ~/fig/.claude/dudes/dude/CLAUDE.md
      """
      You are dude.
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
      """
      made: dude
      """
    * > dude forks
      | dude ⑂ feat |

  Scenario: Rm dude keeps the rules of its fork in forks, and new prints only made
    * > dude rm dude
      | removed: dude |
    * > cat ~/.claude/dude/forks/7f1a2b62-3000-4000-8000-000000003002/CLAUDE.md
      """
      You are dude.
      """
    * > dude new
      """
      made: dude
      """

  @roster:removedlive
  Scenario: A live session renamed to dude takes the name
    * > dude -rm dude
      """
      dude is dude1 now
      back: dude1
      """

  @roster:removedlive
  Scenario: A live dude named dude is the only one listed
    * > dude ls
      """
        1  dude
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
        1  quill
      """

  @roster:removedfree
  Scenario: -rm dude right after rm brings the dude back as dude
    * > dude rm dude
      | removed: dude |
    * > dude -rm dude
      | back: dude |
    * > cat ~/fig/.claude/dudes/dude/CLAUDE.md
      """
      You are dude.
      """

  @roster:removedfree
  Scenario: Rm, then new keeps the name dude, and -rm dude brings the removed one back as dude1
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

  @hook:removed
  Scenario: The fork of a removed dude prints the old rules, with no label
    * > dude rm dude
      | removed: dude |
    * > dude new
      """
      made: dude
      """
    * > dude home_file ~/fig/.claude/dudes/dude/CLAUDE.md
      """
      You are dude.
      """

  @roster:oldremoved
  Scenario: Rm, then new prints only made, and -rm dude leaves the old removed dude1 alone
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

  @roster:oldsilos
  Scenario: Rm, then new prints only made, and -rm dude brings the removed dude back as dude2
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
