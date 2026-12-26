@roster:finches
Feature: Help shows the commands and the words of a sentence

  Scenario: Help lists the commands, the filters and the sentence commands
    * > dude help
      """
      Commands:
        dude abide                  # Watch inbox and return first message
        dude abided [FROM] [REPLY]  # Dequeue wip, optionally reply
        dude ask NAME MESSAGE       # Ask a dude something
        dude bar [PIECE] [on|off]   # Print the bar or one piece: brain, usage or models; on and off switch it
        dude doms                   # List doms: emoji, name, row count
        dude don                    # Show the don of a dom
        dude global [SECTION]       # Print the global CLAUDE.md or one section of it
        dude guide                  # Open The Dude's Guide with a live prompt
        dude help [COMMAND]         # Describe available commands or one specific command
        dude hooks [on|off]         # Put the dude hooks in or out of settings.json
        dude local [SECTION]        # Print the local of this session or one section of it
        dude news [LIMIT]           # Report on latest Claude Code releases
        dude pomo [on]              # Show the pomo timer; on starts it
        dude pub [NAME]             # Register as a pub dude
        dude recap                  # Before a compact, save what you typed in the local (dude hooks on runs it)
        dude reply TO MESSAGE       # Reply to a dude
        dude sub [NAME]             # Register as a sub dude (private to nearest pub)
        dude tcr FILES              # Test && commit || revert
        dude tell NAME MESSAGE      # Tell a dude something
        dude tree                   # Print a tree of all available commands
        dude unpub                  # Tear down all pub dudes
        dude version                # Print the version of dude
        dude yolo                   # Agent view with no permission prompts

      Sentence: dude FILTERS [COMMAND]
      Sentence filters: doms dons ls cores solos idols forks nags loops color NAME core NAME solo NAME idol NAME fork NAME dom NAME don NAME
      Sentence commands: on off sort eli -rm rm color mv new role gig plan cat riley todo todos rules plans cards
      """

  Scenario Outline: Help of a word says in one line what it does
    * > dude help <word>
      | <line> |

    Examples:
      | word   | line                                                                                                   |
      | ls     | dude ls  # List your dudes                                                                             |
      | dom    | dude dom NAME [COMMAND]  # List the dudes of a dom                                                     |
      | dons   | dude dons  # List each dom with its don                                                                |
      | cores  | dude cores [COMMAND]  # List the core dudes                                                            |
      | solos  | dude solos [COMMAND]  # List the solo dudes                                                            |
      | idols  | dude idols [COMMAND]  # List the idol dudes                                                            |
      | forks  | dude forks [COMMAND]  # List the forks                                                                 |
      | core   | dude core NAME [COMMAND]  # Show the core with that name                                               |
      | solo   | dude solo NAME [COMMAND]  # Show the solo with that name                                               |
      | idol   | dude idol NAME [COMMAND]  # Show the idol with that name                                               |
      | fork   | dude fork NAME [COMMAND]  # Show the forks with that name                                              |
      | nags   | dude nags [MESSAGE]  # List the dudes that wait for you                                                |
      | loops  | dude loops  # List the dudes with a loop                                                               |
      | on     | dude [NAME] on  # Bring a dude back with his session                                                   |
      | off    | dude [NAME] off  # Stop a dude and keep his session                                                    |
      | sort   | dude dom NAME sort  # Sort the dudes of a dom, the don first                                           |
      | eli    | dude eli [global\|local]  # Check a rules file for faults, by line                                     |
      | rm     | dude [NAME] rm  # Stop a dude and strike it through in dude ls                                         |
      | -rm    | dude [NAME] -rm  # Bring a removed dude back                                                           |
      | color  | dude [NAME] color [COLOR]  # Show or set the color of a dude                                           |
      | mv     | dude NAME mv NEW  # Give a dude a new name                                                             |
      | new    | dude new [NAME] [color COLOR]  # Make a dude in this folder                                            |
      | role   | dude FILTERS role  # Print the role line of idols and cores                                            |
      | gig    | dude FILTERS gig  # Print the gig line of solos                                                        |
      | cat    | dude cat [SECTION]  # Print your local, or each CLAUDE.md                                              |
      | riley  | dude [NAME] riley  # Print the riley of a dude                                                         |
      | todo   | dude [NAME] todo  # Print the todos of a dude                                                          |
      | rules  | dude [NAME] rules  # Print the rules of a dude                                                         |
      | plans  | dude [NAME] plans  # Print the plans of a dude                                                         |
      | cards  | dude [NAME] cards  # Print the cards of a dude                                                         |
      | plan   | dude [NAME] plan ID  # Print a plan of a dude                                                          |
      | bar    | dude bar [PIECE] [on\|off]  # Print the bar or one piece: brain, usage or models; on and off switch it |
      | global | dude global [SECTION]  # Print the global CLAUDE.md or one section of it                               |
      | local  | dude local [SECTION]  # Print the local of this session or one section of it                           |
      | hooks  | dude hooks [on\|off]  # Put the dude hooks in or out of settings.json                                  |
      | yolo   | dude yolo  # Agent view with no permission prompts                                                     |
      | doms   | dude doms  # List doms: emoji, name, row count                                                         |

  Scenario: Help of two words prints a line for each, in order
    * > dude help ls solos
      """
      dude ls  # List your dudes
      dude solos [COMMAND]  # List the solo dudes
      """

  Scenario: Help of a sentence word and a command word prints both lines
    * > dude help bar on
      """
      dude bar [PIECE] [on|off]  # Print the bar or one piece: brain, usage or models; on and off switch it
      dude [NAME] on  # Bring a dude back with his session
      """

  Scenario: Help of an unknown word among known ones prints the usage
    * > dude help ls gecko
      | Usage: dude FILTERS [COMMAND] |

  Scenario: Help of an unknown word prints the usage
    * > dude help gecko
      | Usage: dude FILTERS [COMMAND] |

  Scenario: Help of recap shows the real commands
    * > dude recap help
      """
      Commands:
        dude recap help [COMMAND]  # Describe subcommands or one specific subcommand
        dude recap tree            # Print a tree of all available commands
      """
