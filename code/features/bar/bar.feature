@roster:whoami
Feature: Bar on and off put the dude bar in and out of the Claude Code status line

  Scenario: Bar on with no settings writes the dude bar
    * > dude bar on
      | bar is on |
    * > grep -c "dude bar" ~/.claude/settings.json
      """
      1
      """

  @settings:theme_env
  Scenario: Bar on keeps the dark theme
    * > dude bar on
      | bar is on |
    * > grep -c dark ~/.claude/settings.json
      """
      1
      """
    * > grep -c "dude bar" ~/.claude/settings.json
      """
      1
      """

  @settings:old_path_theme
  Scenario: Bar on replaces an old dude bar and keeps its refresh
    * > grep -c /old/bin/dude ~/.claude/settings.json
      """
      1
      """
    * > dude bar on
      | bar is on |
    * > grep -c /old/bin/dude ~/.claude/settings.json
      """
      0
      """
    * > grep -c "dude bar" ~/.claude/settings.json
      """
      1
      """
    * > grep -c "refreshInterval.*5" ~/.claude/settings.json
      """
      1
      """

  @roster:barless
  Scenario: A piece on with the bar off shows in the bar after a turn
    * > dude bar
      | the bar is off, put it on with: dude bar on |
    * > dude bar brain on
      | bar is on   |
      | brain is on |
    * > dude bar < ~/status.json
      | 🧠 |

  @settings:our_bar
  Scenario: Bar on twice says it is on already
    * > dude bar on
      | bar is on already |

  @settings:other_bar
  Scenario: Bar on leaves the status line of another tool as it is
    * > cp ~/.claude/settings.json ~/before
    * > dude bar on
      | another status line is in ~/.claude/settings.json, take it out and type: dude bar on |
    * > diff -s ~/before ~/.claude/settings.json
      | are identical |

  @settings:broken_theme
  Scenario: Broken settings stay as they are
    * > cp ~/.claude/settings.json ~/before
    * > dude bar on
      | ~/.claude/settings.json is not valid JSON, repair it and type the command again |
    * > diff -s ~/before ~/.claude/settings.json
      | are identical |

  @settings:dude_status_line_keys
  Scenario: Dude bar off takes its status line out and keeps the dark theme and CLAUDE_X
    * > grep -c statusLine ~/.claude/settings.json
      """
      1
      """
    * > dude bar off
      | bar is off |
    * > grep -c statusLine ~/.claude/settings.json
      """
      0
      """
    * > grep -c dark ~/.claude/settings.json
      """
      1
      """
    * > grep -c CLAUDE_X ~/.claude/settings.json
      """
      1
      """

  @settings:theme_env
  Scenario: Bar on and off gives the same settings back
    * > cp ~/.claude/settings.json ~/before
    * > dude bar on
      | bar is on |
    * > dude bar off
      | bar is off |
    * > diff -s ~/before ~/.claude/settings.json
      | are identical |

  @settings:theme_only
  Scenario: Bar off with no dude bar
    * > dude bar off
      | bar is off already |

  @settings:other_bar
  Scenario: Bar off leaves the status line of another tool as it is
    * > cp ~/.claude/settings.json ~/before
    * > dude bar off
      | another status line is there |
    * > diff -s ~/before ~/.claude/settings.json
      | are identical |

  Scenario: A piece goes off and on again
    * > dude bar brain off
      | brain is off |
    * > dude bar sort
      | brain off |
    * > dude bar brain on
      | brain is on |

  Scenario: A piece that is off by default can be on
    * > dude bar pomo on
      | pomo is on |
    * > dude bar sort
      | pomo on |

  Scenario: An unknown piece says so
    * > dude bar nope on
      | no piece named nope, pick from: brain, pomo, sun, moon, models, account |

  Scenario: Sort lists the pieces
    * > dude bar sort
      """
      bar off
      brain on
      pomo off
      sun on
      moon on
      models on
      account off
      """

  Scenario: Sort puts the named pieces first
    * > dude bar sort models usage
      """
      bar off
      models on
      sun on
      moon on
      brain on
      pomo off
      account off
      """

  Scenario: Sort takes the brain by its word
    * > dude bar sort models brain usage
      """
      bar off
      models on
      brain on
      sun on
      moon on
      pomo off
      account off
      """

  @bar:models_off
  Scenario: Sort keeps a piece that is off
    * > dude bar sort usage
      """
      bar off
      sun on
      moon on
      brain on
      pomo off
      models off
      account off
      """

  Scenario: Other words print the usage
    * > dude bar nope on off
      | Usage: dude bar [on\|off\|PIECE...\|PIECE on\|off\|sort [PIECE...]] |
      | pieces: brain pomo sun moon models account |

  Scenario Outline: A word that is no piece is named, for <line>
    * > dude <line>
      """
      no piece named nope, pick from: brain, pomo, sun, moon, models, account
      """

    Examples:
      | line           |
      | bar nope       |
      | bar brain nope |
      | bar sort nope  |
