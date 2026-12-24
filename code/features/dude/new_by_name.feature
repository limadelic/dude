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
      | --bg --name robin --add-dir $HOME/elm/.claude/dudes/robin --settings {"env":{"CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD":"1"}} --dangerously-skip-permissions Say your name and your job in one line. |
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

  Scenario Outline: A word that is not a name gives the same failure as before and makes nothing
    Given I am wren
    * > dude new <word>
      | failed: set too wide |
      | exit 1 |
    * no claude call was made
    Examples:
      | word  |
      | solo  |
      | fork  |
      | dom   |
      | color |
      | core  |
      | idol  |
      | don   |
      | silo  |
      | off   |
      | rob-in |
      | robin* |
      | -rm   |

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

  Scenario: New alone gives the same failure as before and makes nothing
    Given I am wren
    * > dude new
      | failed: set too wide |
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
      | new gull                 | gull    |
      | new solo gull dom elm    | gull    |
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
      | --bg --name robin --add-dir $HOME/fig/.claude/dudes/robin --settings {"env":{"CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD":"1"}} --dangerously-skip-permissions Say your name and your job in one line. |
