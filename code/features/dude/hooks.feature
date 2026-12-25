@roster:stops
Feature: Hooks on and off put the dude hooks in and out of the Claude Code settings

  Scenario: No settings file makes one with the three hooks
    * > dude hooks on
    * the screen shows
      """
      hooks are on
      """
    * the exit is 0
    * the settings.json holds
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            }
          ],
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "compact",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        }
      }
      """

  Scenario: Hooks on two times change nothing the second time
    * > dude hooks on
    * the settings.json is remembered
    * > dude hooks on
    * the screen shows
      """
      hooks are on already
      """
    * the exit is 0
    * the settings.json is unchanged

  Scenario: Hooks on then off gives back the same settings
    * the settings.json is
      """
      {
        "theme": "dark",
        "env": {
          "CLAUDE_X": "1"
        }
      }
      """
    * > dude hooks on
    * > dude hooks off
    * the screen shows
      """
      hooks are off
      """
    * the exit is 0
    * the settings.json holds
      """
      {
        "theme": "dark",
        "env": {
          "CLAUDE_X": "1"
        }
      }
      """

  Scenario: Hooks off with no hooks changes nothing and says it is off already
    * the settings.json is
      """
      {
        "theme": "dark"
      }
      """
    * the settings.json is remembered
    * > dude hooks off
    * the screen shows
      """
      hooks are off already
      """
    * the exit is 0
    * the settings.json is unchanged

  Scenario: Hooks off with no settings file makes none
    * > dude hooks off
    * the screen shows
      """
      hooks are off already
      """
    * the exit is 0
    * these files are in the home
      | (.claude/settings.json) |

  Scenario: The user hooks on each of the three events stay in their order
    * the settings.json is
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Read",
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine check"
                }
              ]
            }
          ],
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine save"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "startup",
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine start"
                }
              ]
            }
          ]
        },
        "theme": "dark"
      }
      """
    * the settings.json is remembered
    * > dude hooks on
    * the screen shows
      """
      hooks are on
      """
    * the exit is 0
    * the settings.json holds
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Read",
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine check"
                }
              ]
            },
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            }
          ],
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine save"
                }
              ]
            },
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "startup",
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine start"
                }
              ]
            },
            {
              "matcher": "compact",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        },
        "theme": "dark"
      }
      """
    * > dude hooks off
    * the settings.json holds
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Read",
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine check"
                }
              ]
            }
          ],
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine save"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "startup",
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine start"
                }
              ]
            }
          ]
        },
        "theme": "dark"
      }
      """

  Scenario: A wider matcher recap is the user's line; on adds no second
    * the settings.json is
      """
      {
        "hooks": {
          "PreCompact": [
            {
              "matcher": "auto|manual",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "startup|resume|compact",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        }
      }
      """
    * the settings.json is remembered
    * > dude hooks on
    * the screen shows
      """
      hooks are on
      """
    * the exit is 0
    * the settings.json holds
      """
      {
        "hooks": {
          "PreCompact": [
            {
              "matcher": "auto|manual",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "startup|resume|compact",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ],
          "PreToolUse": [
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            }
          ]
        }
      }
      """
    * > dude hooks off
    * the settings.json holds
      """
      {
        "hooks": {
          "PreCompact": [
            {
              "matcher": "auto|manual",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "startup|resume|compact",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        }
      }
      """

  Scenario: Settings that are not valid JSON change nothing and exit 1
    * the settings.json is
      """
      { "theme": "dark",
      """
    * the settings.json is remembered
    * > dude hooks on
      | settings.json is not valid JSON | |
      | exit 1 | |
    * the settings.json is unchanged

  Scenario: Any other word prints the usage and exits 1
    * > dude hooks nope
      | Usage: dude hooks [on\|off] | |
      | exit 1 | |
    * these files are in the home
      | (.claude/settings.json) |

  Scenario: The dude named dude is denied Bash with the hooks on
    * the session "sid-hook-dude" is named "dude"
    * > dude hooks on
    * the hook "minion dude" runs with '{"session_id":"sid-hook-dude","tool_name":"Bash","tool_input":{}}'
    * the output includes '"permissionDecision":"deny"'
    * the exit is 0

  Scenario: A subagent of the dude named dude is not denied with the hooks on
    * the session "sid-hook-dude" is named "dude"
    * > dude hooks on
    * the hook "minion dude" runs with '{"session_id":"sid-hook-dude","agent_id":"a1","tool_name":"Bash","tool_input":{}}'
    * the output is empty
    * the exit is 0

  Scenario: A session that is not a dude is not denied with the hooks on
    * > dude hooks on
    * the hook "minion dude" runs with '{"session_id":"sid-dune-sage","tool_name":"Bash","tool_input":{}}'
    * the output is empty
    * the exit is 0

  Scenario: A session with no name is not denied with the hooks on
    * > dude hooks on
    * the hook "minion dude" runs with '{"session_id":"sid-nobody","tool_name":"Bash","tool_input":{}}'
    * the output is empty
    * the exit is 0

  Scenario: Recap in a non-dude session prints nothing with hooks on
    * > dude hooks on
    * the hook "recap" runs with '{"session_id":"sid-nobody","cwd":"$HOME/dune","hook_event_name":"SessionStart","source":"compact"}'
    * the output is empty
    * the exit is 0

  Scenario: User startup recap on SessionStart: on adds ours, off keeps it
    * the settings.json is
      """
      {
        "hooks": {
          "SessionStart": [
            {
              "matcher": "startup",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        }
      }
      """
    * the settings.json is remembered
    * > dude hooks on
    * the screen shows
      """
      hooks are on
      """
    * the settings.json holds
      """
      {
        "hooks": {
          "SessionStart": [
            {
              "matcher": "startup",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            },
            {
              "matcher": "compact",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ],
          "PreToolUse": [
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            }
          ],
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        }
      }
      """
    * > dude hooks off
    * the settings.json holds
      """
      {
        "hooks": {
          "SessionStart": [
            {
              "matcher": "startup",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        }
      }
      """

  Scenario: User Bash minion on PreToolUse: on adds ours, off keeps it
    * the settings.json is
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Bash",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            }
          ]
        }
      }
      """
    * the settings.json is remembered
    * > dude hooks on
    * the screen shows
      """
      hooks are on
      """
    * the settings.json holds
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Bash",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            },
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            }
          ],
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "compact",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        }
      }
      """
    * > dude hooks off
    * the settings.json holds
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Bash",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            }
          ]
        }
      }
      """

  Scenario: User manual recap on PreCompact: on adds ours, off keeps it
    * the settings.json is
      """
      {
        "hooks": {
          "PreCompact": [
            {
              "matcher": "manual",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        }
      }
      """
    * the settings.json is remembered
    * > dude hooks on
    * the screen shows
      """
      hooks are on
      """
    * the settings.json holds
      """
      {
        "hooks": {
          "PreCompact": [
            {
              "matcher": "manual",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            },
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ],
          "PreToolUse": [
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "compact",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        }
      }
      """
    * > dude hooks off
    * the settings.json holds
      """
      {
        "hooks": {
          "PreCompact": [
            {
              "matcher": "manual",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        }
      }
      """

  Scenario: A user line in our group stays and off takes only ours
    * the settings.json is
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine save"
                },
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            }
          ]
        }
      }
      """
    * > dude hooks off
    * the screen shows
      """
      hooks are off
      """
    * the exit is 0
    * the settings.json holds
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "/usr/local/bin/mine save"
                }
              ]
            }
          ]
        }
      }
      """

  Scenario: A dude path that is gone is aimed at the current one
    * the settings.json is
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "/old/bin/dude minion dude"
                }
              ]
            }
          ]
        }
      }
      """
    * > dude hooks on
    * the screen shows
      """
      hooks are on
      """
    * the exit is 0
    * the settings.json holds
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            }
          ],
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "compact",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        }
      }
      """

  Scenario: A star group with an old dude path stays and on adds ours
    * the settings.json is
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "*",
              "hooks": [
                {
                  "type": "command",
                  "command": "/old/bin/dude minion dude"
                }
              ]
            }
          ]
        }
      }
      """
    * > dude hooks on
    * the screen shows
      """
      hooks are on
      """
    * the settings.json holds
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "*",
              "hooks": [
                {
                  "type": "command",
                  "command": "/old/bin/dude minion dude"
                }
              ]
            },
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            }
          ],
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "compact",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        }
      }
      """
    * > dude hooks off
    * the settings.json holds
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "*",
              "hooks": [
                {
                  "type": "command",
                  "command": "/old/bin/dude minion dude"
                }
              ]
            }
          ]
        }
      }
      """

  Scenario: A star group on the current dude path makes on already
    * the settings.json is
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "*",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            }
          ],
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ],
          "SessionStart": [
            {
              "matcher": "compact",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        }
      }
      """
    * the settings.json is remembered
    * > dude hooks on
    * the screen shows
      """
      hooks are on already
      """
    * the exit is 0
    * the settings.json is unchanged

  Scenario: A user line dude minion other stays on on and on off
    * the settings.json is
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "dude minion other"
                }
              ]
            }
          ]
        }
      }
      """
    * > dude hooks on
    * > dude hooks off
    * the settings.json holds
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "dude minion other"
                }
              ]
            }
          ]
        }
      }
      """

  Scenario: The hooks show in the help with the bar
    * > dude help
      | Put the dude hooks in or out of settings.json | |
      | exit 0 | |

  Scenario: A name before hooks says the command is not found
    * > dude dude hooks on
      | Could not find command "hooks". | |
      | exit 1 | |
    * these files are in the home
      | (.claude/settings.json) |

  Scenario: Hooks on records the three lines it added
    * > dude hooks on
    * the record holds
      """
      {
        "hooks": [
          {
            "event": "PreToolUse",
            "matcher": "Bash|Edit|Write",
            "command": "$DUDE minion dude"
          },
          {
            "event": "PreCompact",
            "command": "$DUDE recap"
          },
          {
            "event": "SessionStart",
            "matcher": "compact",
            "command": "$DUDE recap"
          }
        ]
      }
      """

  Scenario: Hooks on does not record a line of the user that it left as it was
    * the settings.json is
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Bash",
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE minion dude"
                }
              ]
            }
          ]
        }
      }
      """
    * > dude hooks on
    * the record holds
      """
      {
        "hooks": [
          {
            "event": "PreToolUse",
            "matcher": "Bash|Edit|Write",
            "command": "$DUDE minion dude"
          },
          {
            "event": "PreCompact",
            "command": "$DUDE recap"
          },
          {
            "event": "SessionStart",
            "matcher": "compact",
            "command": "$DUDE recap"
          }
        ]
      }
      """

  Scenario: Hooks on records a dude path that is aimed again at the current one
    * the settings.json is
      """
      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Bash|Edit|Write",
              "hooks": [
                {
                  "type": "command",
                  "command": "/old/bin/dude minion dude"
                }
              ]
            }
          ]
        }
      }
      """
    * > dude hooks on
    * the record holds
      """
      {
        "hooks": [
          {
            "event": "PreToolUse",
            "matcher": "Bash|Edit|Write",
            "command": "$DUDE minion dude"
          },
          {
            "event": "PreCompact",
            "command": "$DUDE recap"
          },
          {
            "event": "SessionStart",
            "matcher": "compact",
            "command": "$DUDE recap"
          }
        ]
      }
      """

  Scenario: Hooks on keeps a recorded line that is still there and drops one that is gone
    * the settings.json is
      """
      {
        "hooks": {
          "PreCompact": [
            {
              "hooks": [
                {
                  "type": "command",
                  "command": "$DUDE recap"
                }
              ]
            }
          ]
        }
      }
      """
    * the record is
      """
      {
        "hooks": [
          {
            "event": "PreCompact",
            "command": "$DUDE recap"
          },
          {
            "event": "PreToolUse",
            "matcher": "Read",
            "command": "/gone/dude minion dude"
          }
        ]
      }
      """
    * > dude hooks on
    * the record holds
      """
      {
        "hooks": [
          {
            "event": "PreCompact",
            "command": "$DUDE recap"
          },
          {
            "event": "PreToolUse",
            "matcher": "Bash|Edit|Write",
            "command": "$DUDE minion dude"
          },
          {
            "event": "SessionStart",
            "matcher": "compact",
            "command": "$DUDE recap"
          }
        ]
      }
      """

  Scenario: Hooks on already leaves the record as it was
    * > dude hooks on
    * the record is remembered
    * > dude hooks on
    * the screen shows
      """
      hooks are on already
      """
    * the exit is 0
    * the record is unchanged

  Scenario: Hooks on over a record that is not valid JSON writes it new
    * the record is
      """
      { "hooks":
      """
    * > dude hooks on
    * the screen shows
      """
      hooks are on
      """
    * the record holds
      """
      {
        "hooks": [
          {
            "event": "PreToolUse",
            "matcher": "Bash|Edit|Write",
            "command": "$DUDE minion dude"
          },
          {
            "event": "PreCompact",
            "command": "$DUDE recap"
          },
          {
            "event": "SessionStart",
            "matcher": "compact",
            "command": "$DUDE recap"
          }
        ]
      }
      """

  Scenario: Hooks off takes the record out
    * > dude hooks on
    * > dude hooks off
    * the screen shows
      """
      hooks are off
      """
    * the exit is 0
    * these files are in the home
      | (.claude/dude/settings.json) |

  Scenario: Hooks off already takes a stale record out
    * the settings.json is
      """
      {
        "theme": "dark"
      }
      """
    * the record is
      """
      {
        "hooks": [
          {
            "event": "PreCompact",
            "command": "$DUDE recap"
          }
        ]
      }
      """
    * > dude hooks off
    * the screen shows
      """
      hooks are off already
      """
    * the exit is 0
    * these files are in the home
      | (.claude/dude/settings.json) |

  Scenario: Hooks on with settings that are not valid JSON leaves the record
    * the settings.json is
      """
      { "theme": "dark",
      """
    * the record is
      """
      {
        "hooks": [
          {
            "event": "PreCompact",
            "command": "$DUDE recap"
          }
        ]
      }
      """
    * the record is remembered
    * > dude hooks on
      | settings.json is not valid JSON | |
      | exit 1 | |
    * the record is unchanged
