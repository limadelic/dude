@roster:whoami
Feature: Bar on and off put the dude bar in and out of the Claude Code status line

  Scenario: Bar on with no settings writes the dude bar
    * > dude bar on
      | bar is on |
    * > cat ~/.claude/settings.json
      | dude bar", |

  @settings:theme_env
  Scenario: Bar on keeps the other settings
    * > dude bar on
      | bar is on |
    * > cat ~/.claude/settings.json
      | "theme": "dark", |
      | dude bar",       |

  @settings:old_path_theme
  Scenario: Bar on replaces an old dude bar
    * > dude bar on
      | bar is on |
    * > cat ~/.claude/settings.json
      | dude bar",           |
      | "refreshInterval": 5 |

  @roster:barless
  Scenario: A part on with the bar off, a turn, then the bar shows it
    * > dude bar
      | the bar is off, put it on with: dude bar on |
    * > dude bar brain on
      | bar is on   |
      | brain is on |
    * > sh -c "$(jq -r .statusLine.command ~/.claude/settings.json)" < ~/status.json > /dev/null
    * > dude bar
      | 🧠 |

  @settings:our_bar
  Scenario: Bar on twice says it is on already
    * > dude bar on
      | bar is on already |

  @settings:other_bar
  Scenario: Another status line stays
    * > dude bar on
      | another status line is there |
    * > cat ~/.claude/settings.json
      | "command": "/usr/local/bin/other status_line" |

  @settings:broken_theme
  Scenario: Broken settings stay as they are
    * > dude bar on
      | settings.json is not valid JSON |
    * > cat ~/.claude/settings.json
      | { "theme": "dark", |

  @settings:dude_status_line_keys
  Scenario: Bar off takes the dude bar out
    * > dude bar off
      | bar is off |
    * > cat ~/.claude/settings.json
      """
      {
        "theme": "dark",
        "env": {
          "CLAUDE_X": "1"
        }
      }
      """

  @settings:theme_env
  Scenario: Bar on and off gives the same settings back
    * > dude bar on
      | bar is on |
    * > dude bar off
      | bar is off |
    * > cat ~/.claude/settings.json
      """
      {
        "theme": "dark",
        "env": {
          "CLAUDE_X": "1"
        }
      }
      """

  @settings:theme_only
  Scenario: Bar off with no dude bar
    * > dude bar off
      | bar is off already |

  @settings:other_bar
  Scenario: Bar off leaves another status line
    * > dude bar off
      | another status line is there |
    * > cat ~/.claude/settings.json
      | "command": "/usr/local/bin/other status_line" |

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
      | no piece named nope |

  Scenario: Sort lists the pieces
    * > dude bar sort
      """
      bar off
      brain on
      pomo off
      usage on
      models on
      account off
      """

  Scenario: Sort puts the named pieces first
    * > dude bar sort models usage
      """
      bar off
      models on
      usage on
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
      usage on
      pomo off
      account off
      """

  @bar:models_off
  Scenario: Sort keeps a piece that is off
    * > dude bar sort usage
      """
      bar off
      usage on
      brain on
      pomo off
      models off
      account off
      """

  Scenario: Other words print the usage
    * > dude bar nope on off
      | Usage: dude bar [on\|off\|PIECE...\|PIECE on\|off\|sort [PIECE...]] |
      | pieces: brain pomo usage models account |

  Scenario Outline: A word that is no piece is named, for <line>
    * > dude <line>
      """
      no piece named nope
      """

    Examples:
      | line           |
      | bar nope       |
      | bar brain nope |
      | bar sort nope  |
