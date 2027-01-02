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

  Rule: A command to the live dude leaves the removed row as it is

    @roster:removedmv
    Scenario: Color paints the live dude and the removed dude keeps its row
      * > cd ~/fig
      * > dude dude color red
        """
        dude is dude2 now
          dude
        """
      * > dude dude2 off
        | dude2 is removed, bring it back with: dude dude2 on |

    @roster:removedmv
    Scenario: Off stops the live dude and the removed dude keeps its row
      * > cd ~/fig
      * > dude dude off
        """
        dude is dude2 now
        off: dude
        """
      * > dude dude on
        | on: dude |
      * > dude dude2 off
        | dude2 is removed, bring it back with: dude dude2 on |

    @roster:removedmv
    Scenario: A message reaches the live dude and the removed dude keeps its row
      * > cd ~/fig
      * > dude dude hi there
        """
        dude is dude2 now
        “hi there” → sent to dude
        """
      * > dude dude2 off
        | dude2 is removed, bring it back with: dude dude2 on |

    @roster:removedmv
    Scenario: A fork of a live dude with no row fails and the removed dude keeps its row
      * > cd ~/fig
      * > dude dude new fork feat
        """
          dude
        dude is dude2 now
        dude ⑂ feat: no folder
        """
      * > dude dude2 off
        | dude2 is removed, bring it back with: dude dude2 on |

  Rule: A removed dude stays out while its own job has its name

    @roster:ownlive
    Scenario Outline: Its own job works, and a command does not find the removed dude
      * > cd ~/fig
      * > dude dude <command>
        """
        dude is removed, bring it back with: dude dude on
        """

      Examples:
        | command   |
        | off       |
        | hi there  |
        | color red |
        | mv dude5  |

    @roster:ownstop
    Scenario Outline: Its own job is stopped, and a command does not find the removed dude
      * > cd ~/fig
      * > dude dude <command>
        """
        dude is removed, bring it back with: dude dude on
        """

      Examples:
        | command   |
        | off       |
        | color red |

  Rule: A fork of a removed dude is refused

    @roster:removedmv
    Scenario: A fork of a removed dude is refused, not sent
      * > cd ~/fig
      * > dude "dude2 ⑂ nope" hello there
        | no dude named dude2 ⑂ nope |
      * > dude "dude2 ⑂ nope" on
        | no dude named dude2 ⑂ nope |
