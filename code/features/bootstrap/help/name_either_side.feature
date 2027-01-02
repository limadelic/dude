Feature: Name either side

  Rule: Each command takes the name before or after it

    @roster:order
    Scenario Outline: <command> takes <name> in either order
      * > dude <line>
        | <out> |

      Examples:
        | name   | command | line               | out                 |
        | dude   | mv      | dude mv wally      | dude is wally now   |
        | dude   | mv      | mv dude wally      | dude is wally now   |
        | walter | mv      | walter mv wally    | walter is wally now |
        | walter | mv      | mv walter wally    | walter is wally now |
        | dude   | rm      | dude rm            | removed: dude       |
        | dude   | rm      | rm dude            | removed: dude       |
        | walter | rm      | walter rm          | removed: walter     |
        | walter | rm      | rm walter          | removed: walter     |
        | dude   | off     | dude off           | off: dude           |
        | dude   | off     | off dude           | off: dude           |
        | walter | off     | walter off         | off: walter         |
        | walter | off     | off walter         | off: walter         |
        | dude   | on      | dude on            | dude is on already  |
        | dude   | on      | on dude            | dude is on already  |
        | walter | on      | walter on          | walter is on already |
        | walter | on      | on walter          | walter is on already |
        | @rm    | mv      | @rm mv wally       | rm is wally now     |
        | @rm    | mv      | mv @rm wally       | rm is wally now     |
        | @rm    | rm      | @rm rm             | removed: rm         |
        | @rm    | rm      | rm @rm             | removed: rm         |
        | @rm    | off     | @rm off            | off: rm             |
        | @rm    | off     | off @rm            | off: rm             |
        | @rm    | on      | @rm on             | rm is on already    |
        | @rm    | on      | on @rm             | rm is on already    |

    @roster:duded
    Scenario Outline: color takes dude in either order
      * > dude <line>
        | elm |
        |   dude |
      * > dude color
        | green |

      Examples:
        | line             |
        | dude color green |
        | color dude green |

    @roster:figforks
    Scenario: A new fork with the name last takes that dude
      * > dude new fork kit otter
        | made: otter ⑂ kit |
