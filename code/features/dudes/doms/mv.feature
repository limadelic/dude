Feature: Doms mv
  Dom mv points a dom to another folder, and the home is ~.

  Rule: A dom points to another folder

    @roster:renaming
    Scenario: A named dom points to the new folder, and its link follows
      * > dude dom plum mv ~/fig
        | moved plum: ~/plum → ~/fig |
      * > readlink ~/dom/plum
        """
        ~/fig
        """

    @roster:renaming
    Scenario: The dom shows the same list and heading before and after
      * > dude dom plum
        | 🎳 plum |
      * > dude dom plum mv ~/fig
        | moved plum: ~/plum → ~/fig |
      * > dude dom plum
        | 🎳 plum |

    @roster:pointing
    Scenario: With no name the dom is dude, and its dudes stay
      * > dude dom dude
        | 🎳 dude |
        | wren |
        | kite |
      * > dude dom mv ~/fig
        | moved dude: ~/dude → ~/fig |
      * > readlink ~/dom/dude
        """
        ~/fig
        """
      * > dude dom dude
        | 🎳 dude |
        | wren |
        | kite |

    @roster:pointing
    Scenario: A dom moved back to its old folder is as it was
      * > dude dom dude
        | 🎳 dude |
        | wren |
        | kite |
      * > dude dom dude mv ~/fig
        | moved dude: ~/dude → ~/fig |
      * > dude dom dude mv ~/dude
        | moved dude: ~/fig → ~/dude |
      * > readlink ~/dom/dude
        """
        ~/dude
        """
      * > dude dom dude
        | 🎳 dude |
        | wren |
        | kite |

    @roster:pointing
    Scenario: With no name the dom dude moves to the home, and the list stays the same
      * > dude dom mv ~
        | moved dude: ~/dude → ~ |
      * > readlink ~/dom/dude
        """
        ~
        """
      * > dude ls
        """
        🎳 dude
          1  kite
          2  wren
        🔴 bay
          3  heron
        """

    @roster:pointing
    Scenario: A fork dom moved to a folder prints the folder it leads to
      * > dude new dom dude ⑂ kit
        | made: dude ⑂ kit |
      * > dude dom "dude ⑂ kit" mv ~/fig
        | moved dude ⑂ kit: ~/dude → ~/fig |

    @roster:plumlink
    Scenario: A dom whose label is its name link moves to another folder
      * > dude dom plum mv ~/fig
        | moved plum: ~/plum → ~/fig |
      * > dude otter off
        | off: otter |
      * > dude otter on
        | on: otter |

  Rule: After a move to the home, dudes start in the old folder

    @roster:pointing
    Scenario: A dude made in the home after the move starts in its dom
      * > dude dom mv ~
        | moved dude: ~/dude → ~ |
      * > cd ~
      * > dude new fern
        | made: fern |
      * > dude ls fern
        """
        🎳 dude
          fern
        """
      * > grep -ho '"cwd":"[^"]*"' ~/.claude/jobs/*/state.json
        | "cwd":"$HOME/dom/dude  🎳" |

    @roster:pointing
    Scenario: A robin made in the dom after the move starts in the old folder
      * > dude dom mv ~
        | moved dude: ~/dude → ~ |
      * > dude new robin dom dude
        | made: robin |
      * > grep -ho '"cwd":"[^"]*"' ~/.claude/jobs/*/state.json
        | "cwd":"$HOME/dom/dude  🎳" |
      * > readlink ~/dom/"dude  🎳"
        """
        ~/dude
        """

    @roster:pointing
    Scenario: Wren comes back in the folder it has after the move
      * > dude dom mv ~
        | moved dude: ~/dude → ~ |
      * > dude wren off
        | off: wren |
      * > dude wren on
        | on: wren |
      * > grep -ho '"cwd":"[^"]*"' ~/.claude/jobs/*/state.json
        | "cwd":"$HOME/dom/dude  🎳" |
      * > readlink ~/dom/"dude  🎳"
        """
        ~/dude
        """

    @roster:pointing
    Scenario: A fork made after the move starts in the old folder
      * > dude dom mv ~
        | moved dude: ~/dude → ~ |
      * > dude wren new fork kit
        | made: wren ⑂ kit |
      * > grep -ho '"cwd":"[^"]*"' ~/.claude/jobs/*/state.json
        | "cwd":"$HOME/dude" |
      * > readlink ~/dom/"dude  🎳"
        """
        ~/dude
        """

    @roster:pointing
    Scenario: A dude removed and brought back after the move starts in the old folder
      * > dude dom mv ~
        | moved dude: ~/dude → ~ |
      * > dude wren rm
        | removed: wren |
      * > dude wren -rm
        | back: wren |
      * > grep -ho '"cwd":"[^"]*"' ~/.claude/jobs/*/state.json
        | "cwd":"$HOME/dom/dude  🎳" |
      * > readlink ~/dom/"dude  🎳"
        """
        ~/dude
        """

    @roster:pointing
    Scenario: Wren comes back after the move to the home and the move back
      * > dude dom mv ~
        | moved dude: ~/dude → ~ |
      * > dude dom mv ~/dude
        | moved dude: ~ → ~/dude |
      * > readlink ~/dom/"dude  🎳"
        """
        dude
        """
      * > dude wren off
        | off: wren |
      * > dude wren on
        | on: wren |

  Rule: A dude keeps its todo and its dom

    @roster:pointing
    Scenario: A robin made after the move keeps its todo
      * > dude dom mv ~
        | moved dude: ~/dude → ~ |
      * > dude new robin dom dude
        | made: robin |
      * > dude robin todo
        | robin |
        | no todos |
      * > dude robin set now "x"
      * > dude robin todo
        | robin |
        | 1  now: x |

    @roster:pointing
    Scenario: The todo of a fork is the same before and after its dom moves
      * > dude wren new fork kit
        | made: wren ⑂ kit |
      * > dude "wren ⑂ kit" set now "water the sprouts"
      * > dude "wren ⑂ kit" todo
        | wren ⑂ kit |
        | 1  now: water the sprouts |
      * > dude dom mv ~
        | moved dude: ~/dude → ~ |
      * > dude "wren ⑂ kit" off
        | off: wren ⑂ kit |
      * > dude "wren ⑂ kit" on
        | on: wren ⑂ kit |
      * > dude "wren ⑂ kit" todo
        | wren ⑂ kit |
        | 1  now: water the sprouts |

    @roster:strangers
    Scenario: A dude that is not in the list of dudes stays in its dom after the move
      * > dude dom mv ~
        | moved dude: ~/dude → ~ |
      * > dude ls
        """
        🎳 dude
          1  finch
          2  heron
          3  kite
          4  wren
        """

  Rule: A new dude gets its home in the new folder of the dom

    @roster:pointing
    Scenario: A dude made in a fork dom after a move to a folder gets its home there
      * > dude new dom dude ⑂ kit
        | made: dude ⑂ kit |
      * > dude dom mv ~/fig
        | moved dude: ~/dude → ~/fig |
      * > dude new fern dom "dude ⑂ kit"
        | made: fern |
      * > ls ~/fig/.claude/dudes
        """
        fern
        """

    @roster:pointing
    Scenario: A dude made in a fork dom after a move to the home gets its home with the dudes of the dom
      * > dude new dom dude ⑂ kit
        | made: dude ⑂ kit |
      * > dude dom mv ~
        | moved dude: ~/dude → ~ |
      * > dude new fern dom "dude ⑂ kit"
        | made: fern |
      * > dude new robin dom dude
        | made: robin |
      * > ls ~/.claude/dudes
        """
        fern
        robin
        """

  Rule: The links follow the dom

    @roster:pointing
    Scenario: A fork dom follows its dom to the home and back
      * > dude new dom dude ⑂ kit
        | made: dude ⑂ kit |
      * > dude dom mv ~
        | moved dude: ~/dude → ~ |
      * > readlink ~/dom/"dude ⑂ kit"
        """
        ~/dude
        """
      * > dude dom mv ~/dude
        | moved dude: ~ → ~/dude |
      * > readlink ~/dom/"dude ⑂ kit"
        """
        dude
        """

    @roster:pointing
    Scenario: A fork dom moved home and then away is back with its dom
      * > dude new dom dude ⑂ kit
        | made: dude ⑂ kit |
      * > dude dom mv ~
        | moved dude: ~/dude → ~ |
      * > dude dom mv ~/fig
        | moved dude: ~ → ~/fig |
      * > readlink ~/dom/"dude ⑂ kit"
        """
        dude
        """

  Rule: What is not part of the move stays as it is

    @roster:pointing
    Scenario: The link with no space is left as it is after the move
      * > dude dom mv ~
        | moved dude: ~/dude → ~ |
      * > dude wren off
        | off: wren |
      * > dude wren on
        | on: wren |
      * > readlink ~/dom/"dude🎳"
        """
        dude
        """

    @roster:pointing
    Scenario: A fork dom with a folder of its own keeps it when its dom moves
      * > dude new dom dude ⑂ kit
        | made: dude ⑂ kit |
      * > dude dom "dude ⑂ kit" mv ~/fig
        | moved dude ⑂ kit: ~/dude → ~/fig |
      * > dude dom mv ~
        | moved dude: ~/dude → ~ |
      * > dude new fern dom "dude ⑂ kit"
        | made: fern |
      * > ls ~/fig/.claude/dudes
        """
        fern
        """
      * > readlink ~/dom/"dude ⑂ kit"
        """
        ~/fig
        """

  Rule: A move that can not be is refused

    @roster:renaming
    Scenario: A folder that is not there is refused
      * > dude dom plum mv ~/nope
        | no folder at ~/nope |

    @roster:renaming
    Scenario: An unknown dom is refused
      * > dude dom nope mv ~/fig
        | unknown dom: nope |

    @roster:pointing
    Scenario: A dom that is in the folder already is refused
      * > dude dom mv ~
        | moved dude: ~/dude → ~ |
      * > dude dom mv ~
        | dom dude is in ~ already |

    @roster:plumlink
    Scenario: A dom whose label is its name link does not move home
      * > dude dom plum mv ~
        | dom plum can not move to ~, its dudes would not start there |
      * > readlink ~/dom/plum
        """
        ~/plum
        """

    @roster:unlabeled
    Scenario: A dom with no label does not move home
      * > dude dom plum mv ~
        | dom plum can not move to ~, its dudes would not start there |
