@roster:finches
Feature: Help shows the commands and the words of a sentence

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
      | dude migos                # Show your migos |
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
      | Sentence commands: on off sort eli -rm rm color mv timeout new role gig plan cat |
      | locals riley todo plans cards rules todos |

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

  Scenario: Help of global shows its cut form
    * > dude help global
      """
      dude global [SECTION]          # Print the global CLAUDE.md or one section of it
      dude global SECTION add WORDS  # Add an item to a section
      dude global SECTION rm N...    # Cut the lines with these numbers from a section
      """

  Scenario: Help of two words prints a line for each, in order
    * > dude help ls solos
      """
      dude ls          # List your dudes
      dude ls rm N...  # Remove these dudes, take plain sessions off the list
      dude solos [COMMAND]  # List the solo dudes
      """

  Scenario: Help of a sentence word and a command word prints both lines
    * > dude help bar on
      | dude bar [PIECE...] [on\|off] |
      | # Print the bar or pieces: brain, pomo, sun, moon, models, account |
      | on and off switch it |
      | dude bar sort                 # Reset the order of the pieces, then list them |
      | dude bar sort PIECE...        # Put these pieces first, then list them |
      | dude bar account ICON         # Set the icon of your account |
      | dude [NAME] on  # Bring a dude back with his session |

  Scenario: Help of bar prints its form
    * > dude help bar
      | dude bar [PIECE...] [on\|off] |
      | # Print the bar or pieces: brain, pomo, sun, moon, models, account |
      | on and off switch it |
      | dude bar sort                 # Reset the order of the pieces, then list them |
      | dude bar sort PIECE...        # Put these pieces first, then list them |
      | dude bar account ICON         # Set the icon of your account |

  Scenario: Help of an unknown word among known ones prints the usage
    * > dude help ls gecko
      | Usage: dude FILTERS [COMMAND] |

  Scenario: Help of an unknown word prints the usage
    * > dude help gecko
      | Usage: dude FILTERS [COMMAND] |

  Scenario: Help of recap shows its two subcommands, help and tree
    * > dude recap help
      """
      Commands:
        dude recap help [COMMAND]  # Describe subcommands or one specific subcommand
        dude recap tree            # Print a tree of all available commands
      """
