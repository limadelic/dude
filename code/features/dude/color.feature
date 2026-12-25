@roster:painted
Feature: Dude color paints dudes

  Scenario: One dude takes the color
    * > dude idol fig.finch color green
      | fig.finch | green |
    * > dude idol fig.finch
      | fig.finch | green |

  Scenario: Each dude in a set takes the color
    * > dude idols *finch* color green
    * > dude idols *finch*
      | plum.finch | green |
      | fig.finch | green |
      | plum.finch ⑂ tern | green |
      | fig.finch ⑂ egret | green |
    * > dude dom plum
      | plum.wren | default |

  Scenario: A set without forks leaves the forks
    * > dude idols -forks -*lark* color green
    * > dude dom plum forks
      | plum.finch ⑂ tern | default |

  Scenario: Color default clears the color
    * > dude dom plum
      | plum.finch | red |
    * > dude idol plum.finch color default
    * > dude dom plum
      | plum.finch | default |

  Scenario: A wrong color prints the usage
    * > dude ls color gren
      | Usage: |
    * > dude dom plum
      | plum.finch | red |
      | plum.wren | default |

  Scenario: A filter with no match paints nothing
    * > dude idols *gecko* color green
      | 0 dudes |

  Scenario: A dude with no session is named
    * > dude dom fig idols color green
      | failed: no session: fig.lark |
    * > dude dom fig idols
      | fig.finch | green |
      | fig.finch ⑂ egret | green |
      | fig.lark | default |

  Scenario: A set leaves out the forks it does not show
    * > dude idols plum.*
      | plum.finch | red |
      | plum.wren | default |
    * > dude idols plum.* color green
    * > dude idols plum.*
      | plum.finch | green |
      | plum.wren | green |

  Scenario: Color paints the dudes with no color
    * > dude ls -color color green
      | failed: no session: fig.lark |
    * > dude ls
      | plum.wren | green |
      | ash.heron | green |
      | plum.finch ⑂ tern | green |
      | plum.finch | red |
      | fig.finch ⑂ egret | blue |

  Scenario Outline: A set that is everybody is refused
    * > dude <words>
      | failed: set too wide |
    * > dude dom plum
      | plum.finch | red |
      | plum.wren | default |

    Examples:
      | words                     |
      | ls color green            |
      | * color green             |
      | -forks -color color green |
