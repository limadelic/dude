@roster:byname
Feature: New makes a dude by its name alone, in the dom of its caller

  Background:
    Given the parked silo "kestrel" is in off.json with id "7f1a2b3c-0506-4000-8000-000000000506"

  Scenario Outline: A name alone in the session of a dom makes the dude as the long form does
    Given I am wren
    * > dude <sentence>
      | made: robin |
      | exit 0 |
    * the roster row of "robin" is
      | id   | 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d |
      | dom  | elm |
      | type | solo |
      | home | $HOME/elm/.claude/dudes/robin |
    * these files are in the home
      | elm/.claude/dudes/robin/CLAUDE.md |
    * the session of "robin" is in the folder "elm"
    * these claude calls were made
      | --bg --name robin --settings {"hooks":{"SessionStart":[{"hooks":[{"type":"command","command":"DUDE home_file $HOME/elm/.claude/dudes/robin/CLAUDE.md"},{"type":"command","command":"DUDE home_file $HOME/elm/.claude/dudes/robin/CLAUDE.local.md"}]}]}} --dangerously-skip-permissions Say your name and your job in one line. |
    Examples:
      | sentence               |
      | new robin              |
      | new solo robin dom elm |

  Scenario Outline: The dom before new or after the name is the dom of the dude
    Given I am wren
    * > dude <sentence>
      | made: robin |
      | exit 0 |
    * the session of "robin" is in the folder "fig"
    * these files are in the home
      | fig/.claude/dudes/robin/CLAUDE.md |
      | (elm/.claude/dudes/robin) |
    Examples:
      | sentence          |
      | dom fig new robin |
      | new robin dom fig |

  Scenario: A name alone in the session of a fork makes the dude in the dom of the fork
    Given I am wren ⑂ dew
    * > dude new robin
      | made: robin |
      | exit 0 |
    * these files are in the home
      | elm/.claude/dudes/robin/CLAUDE.md |

  Scenario Outline: A name alone takes a color in the same sentence
    Given I am wren
    * > dude <sentence>
      | exit 0 |
    * > dude dom elm
      | robin | orange |
    Examples:
      | sentence                       |
      | new robin color orange         |
      | new robin color orange dom elm |

  Scenario Outline: A word that is not a name shows the usage and makes nothing
    Given I am wren
    * > dude new <word>
      | Usage: dude FILTERS [COMMAND] |
      | exit 1 |
    * no claude call was made
    Examples:
      | word  |
      | solo  |
      | fork  |
      | dom   |
      | color |
      | rob-in |
      | robin* |
      | -rm   |

  Scenario Outline: A command word is refused with the @ form and makes nothing
    Given I am wren
    * > dude new <word>
      | failed: <word> is a command, use @<word> |
      | exit 1 |
    * no claude call was made
    Examples:
      | word  |
      | core  |
      | idol  |
      | don   |
      | silo  |
      | off   |

  Scenario Outline: A bad name changes no roster row and makes no claude call
    Given I am wren
    * > dude new <word>
      | exit 1 |
    * there is no roster row of "<word>"
    * no claude call was made
    Examples:
      | word   |
      | rob-in |
      | robin* |
      | core   |
      | off    |
      | -rm    |

  Scenario: New alone makes the default dude in the dom of the caller
    Given I am wren
    * > dude new
      | made: dude |
      | exit 0 |
    * the roster row of "dude" is
      | id   | 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d |
      | dom  | elm |
      | type | solo |
      | home | $HOME/elm/.claude/dudes/dude |

  Scenario: New alone with no session makes the default dude with no dom
    Given in the folder "fig"
    * > dude new
      | made: dude |
      | exit 0 |
    * the roster row of "dude" is
      | id   | 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d |
      | type | solo |
      | home | $HOME/fig/.claude/dudes/dude |

  Scenario: New with a color alone makes the default dude with the color
    Given I am wren
    * > dude new color blue
      | made: dude |
      | exit 0 |
    * > dude dom elm
      | dude | blue |

  Scenario: The default dude takes the next free number when dude is on the roster
    Given I am wren
    * the roster also has the silo "dude" in dom "elm" with id "1b2c3d4e-6f7a-4b8c-9d0e-1f2a3b4c5d6e"
    * > dude new
      | made: dude1 |
      | exit 0 |
    * the roster row of "dude1" is
      | id   | 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d |
      | dom  | elm |
      | type | solo |
      | home | $HOME/elm/.claude/dudes/dude1 |

  Scenario: The default dude takes the next free number after dude1 when both are taken
    Given I am wren
    * the roster also has the silo "dude" in dom "elm" with id "1b2c3d4e-6f7a-4b8c-9d0e-1f2a3b4c5d6e"
    * the parked silo "dude1" is in off.json with id "2c3d4e5f-7a8b-4c9d-8e1f-2a3b4c5d6e7f"
    * > dude new
      | made: dude2 |
      | exit 0 |

  Scenario: The default dude skips a name that a live session made by hand holds
    Given I am wren
    * the claude job "7f1a2b50" named "dude" with session "7f1a2b40-3000-4000-8000-000000000050" is live
    * > dude new
      | made: dude1 |
      | exit 0 |

  Scenario: The default dude skips a name that is off
    Given I am wren
    * the parked silo "dude" is in off.json with id "3d4e5f6a-8b9c-4d0e-9f2a-3b4c5d6e7f8a"
    * > dude new
      | made: dude1 |
      | exit 0 |

  Scenario: The default dude with a color takes the next free number
    Given I am wren
    * the roster also has the silo "dude" in dom "elm" with id "1b2c3d4e-6f7a-4b8c-9d0e-1f2a3b4c5d6e"
    * > dude new color blue
      | made: dude1 |
      | exit 0 |
    * > dude dom elm
      | dude1 | blue |

  Scenario: A typed dude that is taken fails and makes nothing
    Given I am wren
    * the roster also has the silo "dude" in dom "elm" with id "1b2c3d4e-6f7a-4b8c-9d0e-1f2a3b4c5d6e"
    * > dude new dude
      | failed: dude is there already |
      | exit 1 |
    * no claude call was made

  Scenario Outline: A taken name fails and makes nothing, as the long form does
    Given I am wren
    * > dude <sentence>
      | failed: <name> is there already |
      | exit 1 |
    * no claude call was made
    Examples:
      | sentence                 | name    |
      | new otter                | otter   |
      | new solo otter dom elm   | otter   |
      | new swift                | swift   |
      | new solo swift dom elm   | swift   |
      | new kestrel              | kestrel |
      | new solo kestrel dom elm | kestrel |

  Scenario: A name alone with no session makes a dude with no dom in the folder it is typed in
    Given in the folder "fig"
    * > dude new robin
      | made: robin |
      | exit 0 |
    * the roster row of "robin" is
      | id   | 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d |
      | type | solo |
      | home | $HOME/fig/.claude/dudes/robin |
    * these claude calls were made
      | --bg --name robin --settings {"hooks":{"SessionStart":[{"hooks":[{"type":"command","command":"DUDE home_file $HOME/fig/.claude/dudes/robin/CLAUDE.md"},{"type":"command","command":"DUDE home_file $HOME/fig/.claude/dudes/robin/CLAUDE.local.md"}]}]}} --dangerously-skip-permissions Say your name and your job in one line. |

  Scenario: A removed dude with a dom and a home is made new, and the old home moves under the next number
    Given the home file "elm/.claude/silos/gull/CLAUDE.md" says "You are gull."
    * > dude new solo gull dom elm
      | gull is gull1 now |
      | made: gull |
      | exit 0 |
    * the home file "elm/.claude/silos/gull1/CLAUDE.md" reads "You are gull."
