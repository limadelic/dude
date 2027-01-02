Feature: Beside a removed dude

  Rule: A command to the live dude keeps the other one removed

    @roster:removedmv
    Scenario: Color paints the live dude, the other one stays removed
      * > cd ~/fig
      * > dude dude color red
        """
        dude is dude2 now
          dude
        """
      * > dude dude2 off
        | dude2 is removed, bring it back with: dude dude2 on |

    @roster:removedmv
    Scenario: Off stops the live dude, the other one stays removed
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
    Scenario: A message goes to the live dude, not the removed one
      * > cd ~/fig
      * > dude dude hi there
        """
        dude is dude2 now
        “hi there” → sent to dude
        """
      * > dude dude2 off
        | dude2 is removed, bring it back with: dude dude2 on |

    @roster:removedmv
    Scenario: A fork of the live dude fails, the other stays removed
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
      * > dude ls dude
        """
        0 dudes
        """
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
      * > dude ls dude
        """
        0 dudes
        """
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

  Rule: The fork of a removed dude keeps its old rules

    @roster:removedfree @claude:trusts_fig
    Scenario: Rm dude keeps the rules of its fork in forks, and new prints only made
      The fork dude ⑂ feat has the id 7f1a2b62-3000-4000-8000-000000003002 in the removedfree roster, and its rules are kept in the forks folder under that id.
      * > cd ~/fig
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

    @roster:removedfree @claude:trusts_fig
    Scenario: The fork of a removed dude prints the old rules, with no label
      * > cd ~/fig
      * > dude rm dude
        | removed: dude |
      * > dude new
        """
        made: dude
        """
      * > dude home_file ~/fig/.claude/dudes/dude/CLAUDE.md < ~/removed.json
        """
        You are dude.
        """
