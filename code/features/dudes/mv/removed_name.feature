Feature: Removed name

  Rule: Mv of a live dude gives its removed twin a 1

    @roster:walters
    Scenario: The live walter gets a new name and the removed one is walter1
      * > dude walter mv sage
        """
        walter is walter1 now
        walter is sage now
        """
      * > dude ls
        """
        ❔ no dom
          1  sage
        """
      * > dude walter1 off
        | walter1 is removed, bring it back with: dude walter1 on |

    @roster:walters
    Scenario: The live walter moves to plum and the removed one is walter1
      * > dude walter mv dom plum
        """
        walter is walter1 now
        moved walter: no dom → ~/dom/plum  🎳
        """
      * > dude ls
        | walter |
      * > grep -c dom/plum ~/.claude/jobs/7f1a2b71/state.json
        """
        2
        """
      * > dude walter1 off
        | walter1 is removed, bring it back with: dude walter1 on |

  Rule: The removed twin keeps its job and its fork

    @roster:waltersfork
    Scenario: A new name leaves the removed walter1 its fork
      * > dude walter mv sage
        """
        walter is walter1 now
        walter ⑂ dew is walter1 ⑂ dew now
        walter is sage now
        """
      * > dude walter1 off
        | walter1 is removed, bring it back with: dude walter1 on |
      * > dude walter1 ⑂ dew off
        | off: walter1 ⑂ dew |
      * > dude ls
        | sage |

    @roster:waltersfork
    Scenario: Mv to a dom leaves the removed walter1 its fork
      * > dude walter mv dom plum
        """
        walter is walter1 now
        walter ⑂ dew is walter1 ⑂ dew now
        moved walter: no dom → ~/dom/plum  🎳
        """
      * > dude walter1 off
        | walter1 is removed, bring it back with: dude walter1 on |
      * > dude walter1 ⑂ dew off
        | off: walter1 ⑂ dew |
      * > dude ls
        | walter |

    @roster:walters @roster:waltersfork
    Scenario: The fork of the removed walter stays with walter1
      * > dude walter mv sage dom plum
        """
        walter is walter1 now
        walter ⑂ dew is walter1 ⑂ dew now
        walter is sage now
        moved sage: no dom → ~/dom/plum  🎳
        """
      * > dude ls
        | sage |
      * > grep -c dom/plum ~/.claude/jobs/7f1a2b71/state.json
        """
        2
        """
      * > dude walter1 off
        | walter1 is removed, bring it back with: dude walter1 on |

  Rule: The name of the removed twin is refused

    @roster:waltersfork
    Scenario: The live walter cannot move to the name of the removed walter
      * > cp ~/.claude/dude/roster.json ~/before
      * > dude walter mv walter1 dom plum
        """
        walter1 is there already
        """
      * > diff -s ~/before ~/.claude/dude/roster.json
        | are identical |
