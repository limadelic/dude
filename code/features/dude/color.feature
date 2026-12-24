@roster:painted
Feature: Dude color paints silos

  Rule: Color paints each silo in the set

    Scenario: One silo takes the color
      * > dude idol fig.finch color green
        | fig.finch | green |
      * > dude idol fig.finch
        | fig.finch | green |
      * > dude idol fig.finch
        | exit 0 |

    Scenario: Each silo in a set takes the color
      * > dude idols *finch* color green
        | exit 0 |
      * > dude idols *finch*
        | plum.finch | green |
        | fig.finch | green |
        | plum.finch ⑂ tern | green |
        | fig.finch ⑂ egret | green |
      * > dude dom plum
        | plum.wren | default |

    Scenario: A set without its forks leaves the forks as they are
      * > dude idols -forks -*lark* color green
        | exit 0 |
      * > dude dom plum forks
        | plum.finch ⑂ tern | default |

    Scenario: The dom shows the new color
      * > dude idol plum.wren color blue
        | exit 0 |
      * > dude dom plum
        | plum.wren | blue |

    Scenario: The color default clears the color
      * > dude dom plum
        | plum.finch | red |
      * > dude idol plum.finch color default
        | exit 0 |
      * > dude dom plum
        | plum.finch | default |

  Rule: A wrong color changes nothing

    Scenario: A wrong color gives the usage and paints nothing
      * > dude ls color gren
        | Usage: |
        | exit 1 |
      * > dude dom plum
        | plum.finch | red |
        | plum.wren | default |

  Rule: The set must be clear

    Scenario: A filter with no match paints nothing
      * > dude idols *gecko* color green
        | 0 dudes |
        | exit 0 |

  Rule: A silo that cannot take the color is named

    Scenario: A silo with no session is named, and the others take the color
      * > dude dom fig idols color green
        | failed: no session: fig.lark |
        | exit 1 |
      * > dude dom fig idols
        | fig.finch | green |
        | fig.finch ⑂ egret | green |
        | fig.lark | default |

  Rule: A command works on the silos that the set shows

    Scenario: A command on a set leaves out a fork that the set does not show
      * > dude idols plum.*
        | plum.finch | red |
        | plum.wren | default |
      * > dude idols plum.*
        | (moth) |
      * > dude idols plum.* color green
        | (moth) |
        | exit 0 |
      * > dude idols plum.*
        | plum.finch | green |
        | plum.wren | green |

  Rule: Color and its filters

    Scenario: Each silo with no color takes the color
      * > dude ls -color color green
        | failed: no session: fig.lark |
        | exit 1 |
      * > dude ls
        | plum.wren | green |
        | ash.heron | green |
        | plum.finch ⑂ tern | green |
        | plum.finch | red |
        | fig.finch ⑂ egret | blue |

  Rule: A set that is everybody paints nothing

    Scenario Outline: Color refuses a set that is everybody and paints nothing
      * > dude <words>
        | failed: set too wide |
        | exit 1 |
      * > dude dom plum
        | plum.finch | red |
        | plum.wren | default |

      Examples:
        | words                   |
        | ls color green          |
        | * color green           |
        | ls -*finch* color green |
        | ls -forks color green   |
        | -color color green      |
        | ls -color -forks color green |
        | * -color color green     |
        | -forks -color color green |
