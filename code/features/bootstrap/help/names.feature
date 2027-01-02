Feature: Names

  Rule: A word with @ is always a dude

    @roster:order
    Scenario: Rm with @ takes out the dude named rm
      * > dude rm @rm
        | removed: rm |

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
    Scenario: On with @ takes the dude named rm by name
      * > dude on @rm
        | rm is on already |

    @roster:order
    Scenario: A message with @ gets the words
      * > dude @walter hi there
        | “hi there” → sent to walter |

  Rule: A verb with no name means dude or the caller

    @roster:empty @roster:sent
    Scenario Outline: A verb with no name means dude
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

  Rule: A dude named eli acts like each other dude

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
    Scenario: Words in quotes after eli are sent to the dude eli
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

  Rule: A wrong or missing name says what to type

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

    @roster:order @roster:stops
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
        | lst          | lst    |

    @roster:whoami @dude:sprig
    Scenario: Me is no word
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
    Scenario: A command that needs one dude is refused when its words mean more than one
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
    Scenario Outline: Loose words show the usage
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
