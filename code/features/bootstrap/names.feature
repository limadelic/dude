Feature: Names
  A command takes the name of a dude before or after it.
  A word with @ is always a dude.

  Rule: Each command takes the name before or after it

    @roster:order
    Scenario Outline: <command> takes <name> in either order
      * > dude <line>
        """
        <out>
        """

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
    Scenario: New fork with a dude name last forks that dude
      * > dude new fork kit otter
        | made: otter ⑂ kit |

  Rule: A command with no name acts on the dude named dude, or on the caller

    @roster:sent
    Scenario Outline: A command with no name says so when no dude is named dude
      * > dude <sentence>
        | no dude named dude |
      Examples:
        | sentence     |
        | on           |
        | off          |
        | rm           |
        | -rm          |
        | color        |
        | color orange |
        | mv walter    |

    @roster:whoami @dude:sprig
    Scenario: On with no name acts on the caller's own dude in a session
      * > dude on
        """
        lark ⑂ sprig is on already
        """

  Rule: A word with @ is always a dude

    @roster:order
    Scenario: -rm with @ brings the dude named rm back
      * > dude rm @rm
        | removed: rm |
      * > dude -rm @rm
        | back: rm |

    @roster:order
    Scenario: Mv to @wren renames walter to wren
      * > dude mv walter @wren
        | walter is wren now |

    @roster:order
    Scenario: A message with @ gets the words
      * > dude @walter hi there
        | “hi there” → sent to walter |

  Rule: A dude can have the name eli, which is also a command

    @roster:elidude
    Scenario: The dude eli takes color purple
      * > dude eli color purple
        """
        fig
          eli
        """

    @roster:elidude
    Scenario Outline: The dude eli takes <command>
      * > dude eli <command>
        """
        <out>
        """

      Examples:
        | command | out            |
        | mv zed  | eli is zed now |
        | rm      | removed: eli   |

    @roster:elidude
    Scenario: A message in quotes to the dude eli says that eli is off
      * > dude eli "limadelic/eli 8e395cb7 GREEN: 2230 specs"
        | eli is off |

    @roster:elidude
    Scenario: The removed dude eli comes back
      * > dude eli rm
        """
        removed: eli
        """
      * > dude eli -rm
        """
        back: eli
        """

  Rule: A message with @ in it is text

    @roster:order
    Scenario: A message with @ inside its text is text
      * > dude @walter ask @kent
        | “ask @kent” → sent to walter |

    @roster:order
    Scenario: A lone @ in a quoted message is text
      * > dude @walter ask "@ noon"
        | “ask @ noon” → sent to walter |

  Rule: A wrong or missing name is refused

    @roster:order
    Scenario Outline: <line> names no dude
      * > dude <line>
        | <out> |

      Examples:
        | line             | out                  |
        | nobody off       | no dude named nobody |
        | nobody on        | no dude named nobody |
        | nobody color     | no dude named nobody |
        | nobody todos     | no dude named nobody |
        | nobody todo      | no dude named nobody |
        | nobody riley     | no dude named nobody |
        | nobody rules     | no dude named nobody |
        | nobody plans     | no dude named nobody |
        | nobody plan hall | no dude named nobody |
        | nobody cards     | no dude named nobody |
        | nobody cat todos | no dude named nobody |
        | cat nobody todo  | no dude named nobody |
        | nobody mv        | no dude named nobody |
        | nobody tree      | no dude named nobody |
        | off nobody       | no dude named nobody |
        | on nobody        | no dude named nobody |
        | color nobody     | no dude named nobody |
        | todos nobody     | no dude named nobody |
        | todo nobody      | no dude named nobody |
        | nobody ls        | no dude named nobody |
        | ls nobody        | no dude named nobody |
        | mv nobody zed    | no dude named nobody |

    @roster:order
    Scenario Outline: <line> gets its own answer
      * > dude <line>
        | <out> |

      Examples:
        | line                 | out                                          |
        | help xyz             | Usage: dude FILTERS [COMMAND]                |
        | local riley          | no local here or above, start one with: dude set KEY WORDS |

    @roster:stops
    Scenario: A name that is no dude with hooks on says so and writes no settings.json
      * > dude walter hooks on
        | no dude named walter |
      * > ls -A ~/.claude
        """
        agents
        dude
        projects
        sessions
        """

    @roster:order
    Scenario Outline: A word that is no dude says what to type, for <words>
      * > dude <words>
        """
        no dude named <name>, type: dude new <name>, or dude help for the commands
        """

      Examples:
        | words        | name   |
        | dudes        | dudes  |
        | dudes list   | dudes  |
        | silos        | silos  |
        | nobody       | nobody |
        | nobody "hello there" | nobody |
        | lst          | lst    |

    @roster:figforks
    Scenario Outline: A word that is no dude says what to type, with a command after, for <words>
      * > dude <words>
        """
        no dude named <name>, type: dude new <name>, or dude help for the commands
        """

      Examples:
        | words        | name   |
        | walter dudes | walter |

    @roster:whoami @dude:sprig
    Scenario: Me is a name, not the caller
      * > dude me
        """
        no dude named me, type: dude new me, or dude help for the commands
        """

    @roster:switched
    Scenario: A fork name no dude has is refused for each command
      * > dude "otter ⑂ nope" local
        | no dude named otter ⑂ nope |
      * > dude otter ⑂ nope off
        | no dude named otter ⑂ nope |
      * > dude otter ⑂ nope mv kat
        | no dude named otter ⑂ nope |
      * > dude otter ⑂ nope
        | no dude named otter ⑂ nope |

    @roster:order
    Scenario Outline: -rm of a name with no dude says no dude named it, for <line>
      * > dude <line>
        | <out> |

      Examples:
        | line        | out                  |
        | -rm zed     | no dude named zed    |
        | -rm @zed    | no dude named zed    |

    @roster:order
    Scenario: Ls rm with no number is refused, it means more than one dude
      * > dude ls rm
        | that means more than one dude: name one |

    @roster:order
    Scenario Outline: A bad @ name shows the usage, for <line>
      * > dude <line>
        | Usage: |

      Examples:
        | line         |
        | @            |
        | @*           |
        | off @        |
        | rm "@walter now" |
        | off "@walter x"  |
        | "@walter x" mv   |
        | @walter x mv     |
        | on @@x       |
        | off @-rm     |
        | recap @@x    |
        | new @@x      |
        | rm @a b      |

    @roster:order
    Scenario: Mv to a command word is refused
      * > dude mv walter rm
        | rm is a command, use @rm |

    @roster:empty
    Scenario: Mv with no word needs a name
      * > dude mv
        | mv needs a name |

    @roster:empty
    Scenario: Loose words with no dude say to start with yolo
      * > dude hi there
        """
        no dudes yet, start with: dude yolo
        """

    @roster:empty
    Scenario Outline: A new with no name shows the usage
      * > dude <words>
        | Usage: dude FILTERS [COMMAND] |
      Examples:
        | words     |
        | new solo  |
        | new color |

    @roster:whoami @dude:sprig
    Scenario Outline: Rm and mv with no name need a name
      * > dude <sentence>
        | <verb> needs a name |

      Examples:
        | sentence  | verb |
        | rm        | rm   |
        | mv walter | mv   |

    @roster:livefinch
    Scenario: A partial dude name is not a match
      * > dude fig.finc
        """
        no dude named fig.finc, type: dude new fig.finc, or dude help for the commands
        """
