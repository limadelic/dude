@roster:freenew
Feature: New makes a dude with no dom when there is no dom to pick

  Scenario: A name alone with no session makes a dude with no dom in the folder it is typed in
    Given in the folder "fig"
    * > dude new robin
      | made: robin |
      | exit 0 |
    * the roster row of "robin" is
      | id   | 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d |
      | type | solo |
      | home | $HOME/fig/.claude/dudes/robin |
    * these files are in the home
      | fig/.claude/dudes/robin/CLAUDE.md |
    * the files under "fig/.claude/dudes/robin" have no word "dom"
    * the files under "fig/.claude/dudes/robin" have no word "solo"
    * these claude calls were made
      | --bg --name robin --settings {"hooks":{"SessionStart":[{"hooks":[{"type":"command","command":"DUDE home_file $HOME/fig/.claude/dudes/robin/CLAUDE.md"},{"type":"command","command":"DUDE home_file $HOME/fig/.claude/dudes/robin/CLAUDE.local.md"}]}]}} --dangerously-skip-permissions Say your name and your job in one line. |
    * the session of "robin" is in the folder "fig"

  Scenario: A name alone with no roster and no dude folder makes a dude with no dom
    Given the dude folder is not there
    * in the folder "fig"
    * > dude new robin
      | made: robin |
      | exit 0 |
    * the roster row of "robin" is
      | id   | 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d |
      | type | solo |
      | home | $HOME/fig/.claude/dudes/robin |
    * the session of "robin" is in the folder "fig"

  Scenario: A session with no roster row makes a dude with no dom
    Given I am owl
    * in the folder "fig"
    * > dude new robin
      | made: robin |
      | exit 0 |
    * the roster row of "robin" is
      | id   | 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d |
      | type | solo |
      | home | $HOME/fig/.claude/dudes/robin |
    * the session of "robin" is in the folder "fig"

  Scenario: A caller row with no dom typed inside its home makes the dude in the folder the home is in
    Given I am wren
    * in the folder "loon/.claude/silos/wren"
    * > dude new robin
      | made: robin |
      | exit 0 |
    * the roster row of "robin" is
      | id   | 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d |
      | type | solo |
      | home | $HOME/loon/.claude/dudes/robin |
    * these files are in the home
      | loon/.claude/dudes/robin/CLAUDE.md |
    * these claude calls were made
      | --bg --name robin --settings {"hooks":{"SessionStart":[{"hooks":[{"type":"command","command":"DUDE home_file $HOME/loon/.claude/dudes/robin/CLAUDE.md"},{"type":"command","command":"DUDE home_file $HOME/loon/.claude/dudes/robin/CLAUDE.local.md"}]}]}} --dangerously-skip-permissions Say your name and your job in one line. |
    * the session of "robin" is in the folder "loon"

  Scenario: A name alone with a color paints the dude with no dom
    Given I am wren
    * in the folder "loon/.claude/silos/wren"
    * > dude new robin color orange
      | exit 0 |
    * > dude ls silo robin
      | robin | orange |

  Scenario: A taken name fails and makes nothing
    Given I am owl
    * in the folder "fig"
    * > dude new wren
      | failed: wren is there already |
      | exit 1 |
    * no claude call was made

  Scenario: The life of a dude with no dom
    Given I am wren
    * in the folder "loon/.claude/silos/wren"
    * > dude new robin
      | made: robin |
      | exit 0 |
    * > dude ls silo robin
      | robin |
      | exit 0 |
    * > dude silo robin off
      | off: robin |
      | exit 0 |
    * > dude silo robin on
      | on: robin |
      | exit 0 |
    * > dude silo robin mv heron
      | robin is heron now |
      | exit 0 |
    * > dude silo heron rm
      | removed: heron |
      | exit 0 |
    * > dude ls silo heron
      | ~heron |
      | exit 0 |
    * > dude silo heron -rm
      | back: heron |
      | exit 0 |
    * these claude calls were made
      | --bg --name robin --settings {"hooks":{"SessionStart":[{"hooks":[{"type":"command","command":"DUDE home_file $HOME/loon/.claude/dudes/robin/CLAUDE.md"},{"type":"command","command":"DUDE home_file $HOME/loon/.claude/dudes/robin/CLAUDE.local.md"}]}]}} --dangerously-skip-permissions Say your name and your job in one line. |
      | stop 1a2b3c4d |
      | rm 1a2b3c4d |
      | --bg --name robin --resume 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d --settings {"hooks":{"SessionStart":[{"hooks":[{"type":"command","command":"DUDE home_file $HOME/loon/.claude/dudes/robin/CLAUDE.md"},{"type":"command","command":"DUDE home_file $HOME/loon/.claude/dudes/robin/CLAUDE.local.md"}]}]}} --dangerously-skip-permissions |
      | stop 1a2b3c4d |
      | rm 1a2b3c4d |
      | --bg --name heron --resume 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d --settings {"hooks":{"SessionStart":[{"hooks":[{"type":"command","command":"DUDE home_file $HOME/loon/.claude/dudes/heron/CLAUDE.md"},{"type":"command","command":"DUDE home_file $HOME/loon/.claude/dudes/heron/CLAUDE.local.md"}]}]}} --dangerously-skip-permissions |

  Scenario: On with no job and no off.json row resumes a dude with no dom
    * in the folder "loon"
    * > dude silo wren on
      | on: wren |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b3c-0601-4000-8000-000000000601 |

  Scenario Outline: A bad name with no dom makes nothing and gives no claude call
    Given in the folder "fig"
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

  Scenario: A name whose old home is on disk with no roster row is taken and makes nothing
    Given I am wren
    * in the folder "loon/.claude/silos/finch"
    * > dude new finch
      | failed: finch is there already |
      | exit 1 |
    * no claude call was made
