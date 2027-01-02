Feature: New
  A dom is one part of the work, with its own dudes.
  Dude new makes a dude in the dom of its caller, the session that types the command; with no dom, the dude lives in your folder.

  Rule: New makes a dude in a dom and shows it

    @roster:finches
    Scenario: New makes a solo in a dom and shows it
      * > dude new solo robin dom fig
        | made: robin |
      * > dude dom fig solos
        """
        🔴 fig
          robin
        """

    @roster:finches
    Scenario: A new solo shows in its dom
      * > dude new solo robin dom fig
        """
        made: robin
        """
      * > dude dom fig
        """
        🔴 fig
          ~fig
          ~fig.finch
          ~fig.heron
          robin
        """

    @roster:moving
    Scenario: A new dude in a plain dom is in its dom
      * > dude new robin dom fig color orange
        | made: robin |
      * > dude dom fig
        """
        🔴 fig
          robin
          wren
          wren ⑂ dew
        """

  Rule: A new dude goes in the dom of its caller

    @roster:byname @dude:wren
    Scenario Outline: A new dude goes in the dom of its caller
      * > dude <sentence>
        | made: robin |
      * > dude dom elm
        | robin |

      Examples:
        | sentence               |
        | new robin              |
        | new solo robin dom elm |

  Rule: A dom in the sentence sets the dom of the dude

    @roster:byname @dude:wren
    Scenario Outline: A dom given in the sentence sets the dom of the dude
      * > dude <sentence>
        | made: robin |
      * > dude dom fig
        | robin |

      Examples:
        | sentence          |
        | dom fig new robin |
        | new robin dom fig |

    @roster:byname @dude:wren
    Scenario: A new dude with a dom and a color is in that dom
      * > dude new robin dom elm color orange
        | made: robin |
      * > dude dom elm
        | robin |
      * > dude color robin
        """
        elm
          robin
        """
      * > ls ~/elm/.claude/dudes
        | robin |

  Rule: A name alone makes a dude with no dom in your folder

    @roster:freenewbare
    Scenario: A name alone with no session makes a dude in the folder it is typed in
      * > cd ~/fig
      * > dude new robin
        | made: robin |
      * > ls ~/fig/.claude/dudes/robin
        """
        CLAUDE.local.md
        CLAUDE.md
        """
      * > cat ~/fig/.claude/dudes/robin/CLAUDE.md
        """
        You are robin.
        """

    @roster:freenew @dude:owl
    Scenario: A session that is no dude makes a dude with no dom
      * > cd ~/fig
      * > dude new robin
        | made: robin |
      * > dude ls robin
        """
        ❔ no dom
          robin
        """

    @roster:freenew @dude:wren
    Scenario: A caller typed inside its home makes the dude in the folder the home is in
      * > cd ~/loon/.claude/silos/wren
      * > dude new robin
        | made: robin |
      * > ls ~/loon/.claude/dudes
        | robin |

    @roster:freenewbare
    Scenario: A dude with no dom is a solo dude, and its home is its own folder
      * > cd ~/fig
      * > dude new robin
        | made: robin |
      * > dude solos
        | robin |
      * > ls ~/fig/.claude/dudes
        | robin |

  Rule: A dude with no dom lives as the other dudes

    @roster:freenew @dude:wren
    Scenario: A dude made with a color is listed by name
      * > cd ~/loon/.claude/silos/wren
      * > dude new robin color orange
        | made: robin |
      * > dude ls robin
        """
        ❔ no dom
          robin
        """

    @roster:freenew @dude:wren
    Scenario: The life of a dude with no dom
      * > cd ~/loon/.claude/silos/wren
      * > dude new robin
        | made: robin |
      * > dude robin off
        | off: robin |
      * > dude robin on
        | on: robin |
      * > dude robin mv heron
        | robin is heron now |
      * > dude heron rm
        | removed: heron |
      * > dude ls heron
        | heron is removed, bring it back with: dude heron on |
      * > dude heron -rm
        | back: heron |

    @roster:freenew
    Scenario: On turns on a dude with no dom that has no job
      * > cd ~/loon
      * > dude wren on
        | on: wren |

  Rule: With no name new takes the next free number

    @roster:byname @dude:wren
    Scenario: The default dude takes the next free number
      * > dude new
        | made: dude |
      * > dude new
        | made: dude1 |
      * > dude new
        | made: dude2 |

    @roster:byname @dude:wren
    Scenario: A dude that is off keeps its name
      * > dude new
        | made: dude |
      * > dude dude off
        | off: dude |
      * > dude new
        | made: dude1 |

    @roster:byname @dude:wren
    Scenario: New with a color alone makes the default dude
      * > dude new color blue
        | made: dude |
      * > dude dom elm
        """
        elm
          dude
          swift
          wren
        """

  Rule: New takes a color too

    @roster:byname @dude:wren
    Scenario Outline: A color in the same sentence still makes the dude
      * > dude <sentence>
        | made: robin |
      * > dude dom elm
        """
        elm
          robin
          swift
          wren
        """

      Examples:
        | sentence                       |
        | new robin color orange         |
        | new robin color orange dom elm |

  Rule: A folder that claude trusts makes the dude

    @claude:trusts_fig
    Scenario: A folder that the claude trusts makes the dude
      * > cd ~/fig
      * > dude new robin
        | made: robin |

  Rule: New keeps the dudes of an old roster

    @roster:oldroster
    Scenario: A new dude goes into the old roster file, next to the solo wren
      * > cd ~/fig
      * > dude new robin
        | made: robin |
      * > dude solos
        | wren |
        | robin |
      * > ls -A ~/.claude
        """
        jobs
        launches
        projects
        """

  Rule: With @ a command word can be a name

    @roster:freenew
    Scenario: New with @rm and @walter makes the dudes
      * > dude new @rm
        | made: rm |
      * > dude new @walter
        | made: walter |
      * > dude ls
        """
        ❔ no dom
          1  rm
          2  walter
          ~3  wren
        """

  Rule: A removed dude comes back as a new dude

    @roster:byname @dude:wren
    Scenario: The removed gull comes back as a new dude
      * > dude ls gull
        | 0 dudes |
      * > dude new solo gull dom elm
        | made: gull |

  Rule: A failed new leaves nothing and can be typed again

    @claude:broken_then_good @settings:yes
    Scenario: A failed new can be tried again
      * > dude new robin
        """
        the job did not start
        """
      * > dude ls
        | no dudes yet, make one with: dude new |
      * > dude new robin
        | made: robin |

  Rule: When claude is not ready, new says what to type

    @claude:untrusted
    Scenario: An untrusted folder with no terminal fails
      * > dude new robin
        | Workspace not trusted. Run `claude` in        |
        | once and accept the trust prompt, then retry. |
      * > cat ~/.claude/dude/roster.json
        """
        cat: ~/.claude/dude/roster.json: No such file or directory
        """

    @claude:disclaimer
    Scenario: A claude that wants the disclaimer fails with the hint
      * > dude new walter
        """
        run `dude yolo` first
        """
      * > cat ~/.claude/dude/roster.json
        """
        cat: ~/.claude/dude/roster.json: No such file or directory
        """

  Rule: A taken name, a bad name or a removed dom makes nothing

    @roster:finches
    Scenario: A dude that is there fails and does not change
      * > dude new solo otter dom fig
        | otter is there already |
      * > dude dom fig
        """
        🔴 fig
          ~fig
          ~fig.finch
          ~fig.heron
        """

    @roster:finches
    Scenario: A dude cannot go in a removed dom
      * > dude dom fig rm
        """
        removed: 🔴 fig
        removed: fig
        removed: fig.finch
        removed: fig.heron
        """
      * > dude new solo robin dom fig
        | dom fig is removed |

    @roster:byname @dude:wren
    Scenario Outline: A taken name fails and makes nothing
      * > dude new <name>
        | <name> is there already |

      Examples:
        | name  |
        | otter |
        | swift |

    @roster:byname @dude:wren
    Scenario Outline: A word that is not a name shows the usage
      * > dude new <word>
        | Usage: dude FILTERS [COMMAND] |

      Examples:
        | word   |
        | solo   |
        | rob-in |
        | robin* |

    @roster:byname @dude:wren
    Scenario Outline: A command word is refused with the @ form
      * > dude new <word>
        | <word> is a command, use @<word> |

      Examples:
        | word |
        | idol |
        | don  |
        | off  |

    @roster:byname @dude:wren
    Scenario: A taken name in other letters fails with the name of the roster
      * > dude new OTTER
        | otter is there already |

    @roster:byname @dude:wren
    Scenario: A default dude name that is taken fails
      * > dude new
        | made: dude |
      * > dude new dude
        | dude is there already |

    @roster:homeless
    Scenario: New refuses the name of a removed dude whose home is not known
      * > dude new walter
        """
        walter is there already
        """
      * > cat .claude/dudes/walter/notes.md
        """
        keep the rug
        """

    @roster:freenew
    Scenario Outline: A bare command word is refused and makes nothing
      * > dude new <word>
        | <word> is a command, use @<word> |
      * > dude ls
        """
        ❔ no dom
          ~1  wren
        """

      Examples:
        | word |
        | rm   |
        | off  |
        | ls   |
        | yolo |

    @roster:freenew @dude:owl
    Scenario: A taken name fails
      * > cd ~/fig
      * > dude new wren
        | wren is there already |

    @roster:freenewbare
    Scenario Outline: A bad name with no dom makes nothing
      * > cd ~/fig
      * > dude new <word>
        | <message> |
      * > ls -a ~/fig
        """
        .
        ..
        .keep
        """

      Examples:
        | word   | message                       |
        | rob-in | Usage: dude FILTERS [COMMAND] |
        | robin* | Usage: dude FILTERS [COMMAND] |
        | idol   | idol is a command, use @idol  |
        | off    | off is a command, use @off    |
        | all    | all is a command, use @all    |

    @roster:freenew @dude:wren
    Scenario: A name whose old home is there is taken
      * > ls ~/loon/.claude/silos
        | finch |
      * > cd ~/loon/.claude/silos/finch
      * > dude new finch
        | finch is there already |
