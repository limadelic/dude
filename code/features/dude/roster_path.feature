Feature: The roster is kept in the state folder

  @roster:freenew
  Scenario: A new dude with no roster makes the roster in the state folder
    Given the roster is not there
    * in the folder "fig"
    * > dude new robin
      | made: robin |
      | exit 0 |
    * these files are in the home
      | .claude/dude/roster.json |
    * the folder "dude" is not in the home
    * the roster row of "robin" is
      | id   | 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d |
      | type | solo |
      | home | $HOME/fig/.claude/dudes/robin |

  @roster:oldroster
  Scenario: With only the old roster file ls shows its rows
    * > dude ls
      | wren |
      | exit 0 |

  @roster:oldroster
  Scenario: With only the old roster file a new dude is added to the old file
    Given in the folder "fig"
    * > dude new robin
      | made: robin |
      | exit 0 |
    * the old roster row of "robin" is
      | id   | 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d |
      | type | solo |
      | home | $HOME/fig/.claude/dudes/robin |
    * the old roster row of "wren" is
      | id   | 7f1a2b3c-0601-4000-8000-000000000601 |
      | emoji | 🐦 |
      | type | solo |
      | home | $HOME/loon/.claude/silos/wren |
    * the file ".claude/dude/roster.json" is not in the home

  @roster:bothroster
  Scenario: With both roster files only the state folder one counts
    * > dude ls
      | wren |
      | (owl) |
      | exit 0 |
