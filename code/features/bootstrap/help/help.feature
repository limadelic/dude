Feature: Help

  Rule: Help lists the commands and the words

    @roster:finches
    Scenario: Help lists the commands, the filters and the sentence commands
      * > dude help
        | Commands: |
        | dude yolo                               # Agent view with no permission prompts |
        | dude new [NAME] [color COLOR]           # Make a dude in this folder and start him |
        | dude ls                                 # List your dudes |
        | dude [NAME] on                          # Bring a dude back with his session |
        | dude [NAME] off                         # Stop a dude and keep his session |
        | dude NAME mv NEW                        # Give a dude a new name |
        | dude [NAME] rm                          # Move a dude to /tmp |
        | dude bar [PIECE...] [on\|off] |
        | # Print the bar or pieces: brain, pomo, sun, moon, models, account |
        | on and off switch it |
        | dude global [SECTION]                   # Print the global CLAUDE.md or one section of it |
        | dude rug [SECTION\|global [cp\|SECTION]]  # Print the rug or one section |
        | dude local [SECTION]                    # Print the local or one section |
        | dude eli [global\|local]                 # Check a rules file for faults, by line |
        | dude hooks [on\|off]                     # Put the dude hooks in or out of settings.json |
        | dude recap |
        | # Before a compact, save what you typed in the local |
        | (dude hooks on runs it) |
        | More: |
        | dude doms                 # List doms: emoji, name, row count |
        | dude don                  # Show the don of a dom |
        | dude guide                # Open the guide of the book |
        | dude hdd                  # Show the size of the dude and tmp folders |
        | dude help [COMMAND]       # Describe available commands or one specific command |
        | dude pomo [PHASE]         # Start the timer: work, break, long break; -sound -msg |
        | dude set KEY [WORDS\|off]  # Write a line of your local; off cuts it |
        | dude tcr FILES            # Test && commit \|\| revert |
        | dude tree                 # Print a tree of all available commands |
        | dude update               # Update dude to the newest version |
        | dude version              # Print the version of dude |
        | Sentence: dude FILTERS [COMMAND] |
        | Sentence filters: all doms dons ls solos idols forks nags loops color NAME |
        | solo NAME idol NAME fork NAME dom NAME don NAME |
        | Sentence commands: on off sort eli -rm rm color mv timeout new role gig plan cat migos |
        | locals riley todo plans cards rules todos |

  Rule: Help of a word says in one line what it does

    @roster:finches
    Scenario Outline: Help of a word says in one line what it does
      * > dude help <word>
        | <line> |

      Examples:
        | word   | line                                                                                                   |
        | ls     | dude ls          # List your dudes                                                                     |
        | dom    | dude dom NAME [COMMAND]  # List the dudes of a dom                                                     |
        | dons   | dude dons  # List each dom with its don                                                                |
        | solos  | dude solos [COMMAND]  # List the solo dudes                                                            |
        | idols  | dude idols [COMMAND]  # List the idol dudes                                                            |
        | forks  | dude forks [COMMAND]  # List the forks                                                                 |
        | solo   | dude solo NAME [COMMAND]  # Show the solo with that name                                               |
        | idol   | dude idol NAME [COMMAND]  # Show the idol with that name                                               |
        | fork   | dude fork NAME [COMMAND]   # Show the forks with that name                                              |
        | nags   | dude nags [MESSAGE]  # List the dudes that wait for you                                                |
        | loops  | dude loops          # List the dudes with a loop                                                       |
        | on     | dude [NAME] on  # Bring a dude back with his session                                                   |
        | off    | dude [NAME] off  # Stop a dude and keep his session                                                    |
        | sort   | dude dom NAME sort  # Sort the dudes of a dom, the don first                                           |
        | eli    | dude eli [global\|local]  # Check a rules file for faults, by line                                     |
        | rm     | dude [NAME] rm  # Move a dude to /tmp                                                                 |
        | -rm    | dude [NAME] -rm  # Bring a removed dude back                                                           |
        | color  | dude [NAME] color [COLOR]  # Show or set the color of a dude                                           |
        | mv     | dude NAME mv NEW      # Give a dude a new name                                                           |
        | timeout | dude [NAME] timeout [MINUTES]  # Show or set the time limit of a minion                               |
        | new    | dude new [NAME] [color COLOR]  # Make a dude in this folder and start him                              |
        | role   | dude FILTERS role  # Print the role line of idols and dons                                            |
        | gig    | dude FILTERS gig  # Print the gig line of solos                                                        |
        | cat    | dude cat [SECTION]  # Print your local, or each CLAUDE.md                                              |
        | riley  | dude [NAME] riley  # Print the riley of a dude                                                         |
        | todo   | dude [NAME] todo  # Print the todos of a dude                                                          |
        | rules  | dude [NAME] rules   # Print the rules of a dude                                                        |
        | plans  | dude [NAME] plans   # Print the plans of a dude                                                        |
        | cards  | dude [NAME] cards  # Print the cards of a dude                                                         |
        | plan   | dude [NAME] plan ID  # Print a plan of a dude                                                          |
        | global | dude global [SECTION]          # Print the global CLAUDE.md or one section of it                             |
        | local  | dude local [SECTION]  # Print the local or one section |
        | set    | dude set KEY [WORDS\|off]  # Write a line of your local; off cuts it |
        | hooks  | dude hooks [on\|off]  # Put the dude hooks in or out of settings.json                                  |
        | yolo   | dude yolo  # Agent view with no permission prompts                                                     |
        | guide  | dude guide  # Open the guide of the book                                                               |
        | doms   | dude doms  # List doms: emoji, name, row count                                                         |

    @roster:finches
    Scenario: Help of two words prints a line for each, in order
      * > dude help ls solos
        """
        dude ls          # List your dudes
        dude ls rm N...  # Remove these dudes, take plain sessions off the list
        dude solos [COMMAND]  # List the solo dudes
        """

    @roster:finches
    Scenario: Help of a sentence word and a command word prints both lines
      * > dude help bar on
        | dude bar [PIECE...] [on\|off] |
        | # Print the bar or pieces: brain, pomo, sun, moon, models, account |
        | on and off switch it |
        | dude bar sort                 # Reset the order of the pieces, then list them |
        | dude bar sort PIECE...        # Put these pieces first, then list them |
        | dude bar account ICON         # Set the icon of your account |
        | dude [NAME] on  # Bring a dude back with his session |

  Rule: Help of a command shows its forms under the line

    @roster:finches
    Scenario: Help of fork gives its line, then one line for each form
      * > dude help fork
        """
        dude fork NAME [COMMAND]   # Show the forks with that name
        dude fork NAME on          # Start a fork with its session
        dude fork NAME off         # Stop a fork and keep its session
        dude fork NAME mv NEW      # Make a fork a dude with a new name
        dude fork NAME mv dom DOM  # Move a fork to another dom
        dude fork NAME color blue  # Set the color of a fork
        dude fork NAME rm          # Move a fork to /tmp
        """

    @roster:finches
    Scenario: Help of pomo gives its line, then one line for each form
      * > dude help pomo
        """
        dude pomo [PHASE]            # Start the timer: work, break, long break; -sound -msg
        dude pomo                    # Start 25 min of work
        dude pomo break              # Start 5 min of break
        dude pomo long break         # Start 15 min of long break
        dude pomo break -sound -msg  # Start a break, no sound or message
        """

    @roster:finches
    Scenario: Help of new gives its line, then one line for each form
      * > dude help new
        """
        dude new [NAME] [color COLOR]  # Make a dude in this folder and start him
        dude new                       # Make a dude named dude
        dude new NAME                  # Make a dude with that name
        dude new NAME color blue       # Make a dude in one color
        dude new solo NAME dom DOM     # Make a solo dude in a dom
        dude new dom NAME EMOJI        # Make a dom with an icon
        dude new dom NAME ⑂ FORK       # Make a dom for a fork
        dude new fork NAME             # Make a fork of this dude
        """

    @roster:finches
    Scenario: Help of ls gives its line, then the form that takes rows off
      * > dude help ls
        """
        dude ls          # List your dudes
        dude ls rm N...  # Remove these dudes, take plain sessions off the list
        """

    @roster:finches
    Scenario: Help of loops gives its line, then the form that removes loops
      * > dude help loops
        """
        dude loops          # List the dudes with a loop
        dude loops rm N...  # Remove the loops with these numbers
        dude loops off      # Remove all loops
        """

    @roster:finches
    Scenario: Help of todos gives its line, then the forms that cut and set items
      * > dude help todos
        """
        dude [NAME] todos       # Print the todos of a dude
        dude todos rm N...      # Cut the items with these numbers
        dude todos set N WORDS  # Change the words of the item with that number
        """

    @roster:finches
    Scenario: Help of bar gives its line, then the forms that sort the pieces
      * > dude help bar
        | dude bar [PIECE...] [on\|off] |
        | # Print the bar or pieces: brain, pomo, sun, moon, models, account |
        | on and off switch it |
        | dude bar sort                 # Reset the order of the pieces, then list them |
        | dude bar sort PIECE...        # Put these pieces first, then list them |
        | dude bar account ICON         # Set the icon of your account |

    @roster:finches
    Scenario: Help of dom gives its line, then the form that sorts the dudes
      * > dude help dom
        """
        dude dom NAME [COMMAND]  # List the dudes of a dom
        dude dom NAME sort       # Sort the dudes of a dom, the don first
        dude dom [NAME] mv PATH  # Point a dom to another folder
        """

    @roster:finches
    Scenario: Help of timeout gives its line, then the forms that reset and clear the limit
      * > dude help timeout
        """
        dude [NAME] timeout [MINUTES]  # Show or set the time limit of a minion
        dude timeout off               # Set the default limit back to 5 minutes
        dude NAME timeout off          # Clear the time limit of that dude
        dude dom NAME timeout off      # Clear the time limit of that dom
        """

    @roster:finches
    Scenario: Help of nags gives its line, then the form that clears nags
      * > dude help nags
        """
        dude nags [MESSAGE]  # List the dudes that wait for you
        dude nags rm N...    # Clear the nags with these numbers
        dude nags off        # Clear all nags but those that wait on a prompt
        """

    @roster:finches
    Scenario: Help of plans gives its line, then the form that cuts items
      * > dude help plans
        """
        dude [NAME] plans   # Print the plans of a dude
        dude plans rm N...  # Cut the items with these numbers
        """

    @roster:finches
    Scenario: Help of rules gives its line, then the form that cuts items
      * > dude help rules
        """
        dude [NAME] rules   # Print the rules of a dude
        dude rules rm N...  # Cut the items with these numbers
        """

    @roster:finches
    Scenario: Help of color gives its line, then the form that sets the color back
      * > dude help color
        """
        dude [NAME] color [COLOR]  # Show or set the color of a dude
        dude color default         # Set your color back to default
        """

    @roster:finches
    Scenario: Help of mv gives its line, then the form that moves to another dom
      * > dude help mv
        """
        dude NAME mv NEW      # Give a dude a new name
        dude NAME mv dom DOM  # Move a dude to another dom
        """

    @roster:finches
    Scenario: Help of migos gives its line, then the form that sets them
      * > dude help migos
        """
        dude migos                # Show your migos
        dude migos set NAME NAME  # Set your migos
        """

    @roster:finches
    Scenario: Help of global shows its cut form
      * > dude help global
        """
        dude global [SECTION]          # Print the global CLAUDE.md or one section of it
        dude global SECTION add WORDS  # Add an item to a section
        dude global SECTION rm N...    # Cut the lines with these numbers from a section
        """

    @roster:finches
    Scenario: Help of recap shows its two subcommands, help and tree
      * > dude recap help
        """
        Commands:
          dude recap help [COMMAND]  # Describe subcommands or one specific subcommand
          dude recap tree            # Print a tree of all available commands
        """

  Rule: A wrong word after a command prints its help line

    @roster:sent
    Scenario Outline: A command word with one unknown word after dew prints its help line, for <line>
      * > dude <line>
        """
        <out>
        """

      Examples:
        | line             | out                                                                                                    |
        | dew eli rules    | dude eli [global\|local]  # Check a rules file for faults, by line                                     |
        | dew eli nonsense | dude eli [global\|local]  # Check a rules file for faults, by line                                     |
        | dew todo x       | dude [NAME] todo  # Print the todos of a dude                                                          |
        | dew off please   | dude [NAME] off  # Stop a dude and keep his session                                                    |
        | dew bar nope     | dude bar [PIECE...] [on\|off]  # Print the bar or pieces: brain, pomo, sun, moon, models, account; on and off switch it |
        | dew hooks please | dude hooks [on\|off]  # Put the dude hooks in or out of settings.json                                  |

    @roster:figforks
    Scenario Outline: An extra word after <word> prints its usage
      * > dude <word> now
        """
        Usage: dude <word>
        """

      Examples:
        | word    |
        | version |
        | update  |
        | hdd     |

  Rule: More words after a command word go as a message

    @roster:sent
    Scenario Outline: More than one word after a command word is sent to dew, for <line>
      * > dude <line>
        """
        “<text>” → sent to dew
        """

      Examples:
        | line                   | text                |
        | dew donny of           | donny of            |

  Rule: Dashes, extra names and unknown words are refused

    @roster:figforks
    Scenario Outline: A word with dashes gives the usage and sends nothing, for <words>
      * > dude <words>
        """
        Usage: dude FILTERS [COMMAND]
        """

      Examples:
        | words          |
        | --help         |
        | --version      |
        | -h             |
        | dudes --help   |
        | ls --help      |
        | dew --help     |
        | idols --help   |
        | on --help      |
        | rm --help      |
        | ls --limit 3    |

    @roster:figforks
    Scenario Outline: A name after <word> is refused
      * > dude <word> dew
        """
        <word> takes no name
        """

      Examples:
        | word       |
        | transcript |

    @roster:figforks
    Scenario Outline: A word that is no dude says what to type, for <words>
      * > dude <words>
        """
        no dude named <name>, type: dude new <name>, or dude help for the commands
        """

      Examples:
        | words        | name   |
        | walter dudes | walter |

    @roster:figforks
    Scenario Outline: All with a filter beside it is refused, for <line>
      * > dude <line>
        """
        all stands alone, try: dude all COMMAND
        """

      Examples:
        | line       |
        | dom fig all off |
        | -all off   |

    @roster:finches
    Scenario: Help of an unknown word among known ones prints the usage
      * > dude help ls gecko
        | Usage: dude FILTERS [COMMAND] |

    @roster:finches
    Scenario: Help of an unknown word prints the usage
      * > dude help gecko
        | Usage: dude FILTERS [COMMAND] |
