@roster:empty
Feature: A new user starts on a new machine

  Scenario: A new user makes a dom and a solo, then turns the solo off and on
    * in the folder "lanes"
    * > dude new dom lanes 🎳
      | made: 🎳 lanes |
    * > dude new solo walter dom lanes
      | made: walter |
    * > dude dom lanes
      | walter |
    * > dude walter off
      | off: walter |
    * > dude walter on
      | on: walter |
    * > dude dom lanes
      | walter |
    * these claude calls were made
      | --bg --name walter --settings {"hooks":{"SessionStart":[{"hooks":[{"type":"command","command":"DUDE home_file $HOME/lanes/.claude/dudes/walter/CLAUDE.md"},{"type":"command","command":"DUDE home_file $HOME/lanes/.claude/dudes/walter/CLAUDE.local.md"}]}]}} --dangerously-skip-permissions Say your name and your job in one line. |
      | stop 1a2b3c4d |
      | rm 1a2b3c4d |
      | --bg --name walter --resume 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d --settings {"hooks":{"SessionStart":[{"hooks":[{"type":"command","command":"DUDE home_file $HOME/lanes/.claude/dudes/walter/CLAUDE.md"},{"type":"command","command":"DUDE home_file $HOME/lanes/.claude/dudes/walter/CLAUDE.local.md"}]}]}} --dangerously-skip-permissions |
