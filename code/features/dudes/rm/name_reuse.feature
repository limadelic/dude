Feature: Name reuse

  Rule: Rm frees the name, and new takes it

    @roster:removedfree @claude:trusts_fig
    Scenario: Rm dude, then new makes dude
      * > cd ~/fig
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

  Rule: A fork of the removed dude goes with it to dude1

    @roster:removedfree @claude:trusts_fig
    Scenario: A fork of a removed dude moves to dude1
      * > cd ~/fig
      * > dude rm dude
        | removed: dude |
      * > dude new
        """
        made: dude
        """
      * > dude forks
        | dude ⑂ feat |

  Rule: -rm gives the removed dude the first free name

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

  Rule: -rm takes the last of two removed dudes of one name

    @roster:tworemoved
    Scenario: -rm takes the last removed dude and leaves the other removed
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """
      * > dude -rm dude
        """
        back: dude2
        """
      * > dude ls
        """
          1  dude2
        """
      * > dude dude1 off
        | dude1 is removed, bring it back with: dude dude1 on |

  Rule: A live dude takes the name from a removed one

    @roster:removedfree @claude:trusts_fig @roster:removedlive
    Scenario: A live session renamed to dude takes the name
      * > dude -rm dude
        """
        dude is dude1 now
        back: dude1
        """

    @roster:removedfree @claude:trusts_fig @roster:removedlive
    Scenario: A live dude named dude is the only one listed
      * > dude ls
        """
          1  dude
        """

    @roster:removedfree @claude:trusts_fig @roster:removedlive
    Scenario: Off reaches the live dude named dude
      * > dude off dude
        """
        dude is dude1 now
        off: dude
        """

    @roster:removedfree @claude:trusts_fig @roster:removedlive
    Scenario: Rm reaches the live dude named dude
      * > dude rm dude
        """
        dude is dude1 now
        removed: dude
        """

  Rule: A live dude with the name of a removed one gets a new name

    @roster:removedfree @claude:trusts_fig @roster:removedmv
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
