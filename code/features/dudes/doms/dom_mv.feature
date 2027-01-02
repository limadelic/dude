Feature: Dom mv points a dom to another folder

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

  @roster:renaming
  Scenario: A folder that is not there is refused
    * > dude dom plum mv ~/nope
      | no folder at ~/nope |

  @roster:renaming
  Scenario: An unknown dom is refused
    * > dude dom nope mv ~/fig
      | unknown dom: nope |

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
  Scenario: A dom that is in the folder already is refused
    * > dude dom mv ~
      | moved dude: ~/dude → ~ |
    * > dude dom mv ~
      | dom dude is in ~ already |

  @roster:pointing
  Scenario: A fork dom moved to a folder prints the folder it leads to
    * > dude new dom dude ⑂ kit
      | made: dude ⑂ kit |
    * > dude dom "dude ⑂ kit" mv ~/fig
      | moved dude ⑂ kit: ~/dude → ~/fig |
