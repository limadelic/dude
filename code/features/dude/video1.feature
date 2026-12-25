@uninstall @video1
Feature: the script of video 1 runs end to end in one sample home

  Scenario: Video 1 from gem install to gem uninstall
    Given the video 1 project folder
    And a small word folder in place of the one of macOS
    And the stand-in claude
    And donny was made by hand
    When the gem install runs
    Then the install prints the line "Successfully installed duder-0.2.6"
    When the shell runs the line "git init"
    And the shell runs the line "cp -r /usr/share/dict . && git add ."
    Then the command prints nothing
    When the shell runs the line "git commit --allow-empty -m 'before the dude'"
    Then the commit prints the line "6 files changed, 6 insertions(+)"
    When the shell runs the line "grep -rlw rug dict | sort"
    Then the output is:
      """
      dict/web2
      dict/web2a
      dict/words
      """
    When the shell runs dude yolo
    Then the command prints nothing
    And the command exit code is 0
    When the shell runs dude yolo --model opus
    Then the command prints nothing
    Given the global CLAUDE.md is:
      """
      # Core rules

      - run the tests before a commit

      # Shortcuts

      * tldr: say it again in one line
      """
    When the shell runs these in order, each prints
      | dude new | made: dude |
    When the shell runs dude ls
    Then the listing without colours is:
      """
        dude
        donny
      """
    When the shell runs these in order, each prints
      | dude off | off: dude |
      | dude on | on: dude |
      | dude new walter color blue | made: walter |
      | dude walter mv smokey | walter is smokey now |
      | dude smokey mv walter | smokey is walter now |
      | dude rm | removed: dude |
    When the shell runs dude ls
    Then the listing without colours is:
      """
        dude
        walter
        donny
      """
    And the name "dude" is struck through
    When the shell runs these in order, each prints
      | dude -rm | back: dude |
      | dude on | dude is on already |
      | dude bar on | bar is on |
    When the shell runs dude yolo
    Then claude opened these views
      | agents --dangerously-skip-permissions |
      | agents --dangerously-skip-permissions --model opus |
      | agents --dangerously-skip-permissions |
    When the session of dude draws its bar
    And the shell runs dude bar
    Then the output is the bar the session drew
    When the shell runs dude bar brain
    Then the output is only the brain
    When the shell runs these in order, each prints
      | dude bar brain off | brain is off |
      | dude bar brain on | brain is on |
      | dude bar usage off | usage is off |
      | dude bar usage on | usage is on |
      | dude bar models off | models is off |
      | dude bar off | bar is off |
      | dude bar on | bar is on |
      | dude bar models on | models is on |
    When the shell runs dude global
    Then the output is:
      """
      # Core rules

      - run the tests before a commit

      # Shortcuts

      * tldr: say it again in one line
      """
    When the shell runs dude global shortcuts
    Then the output is:
      """
      # Shortcuts

      * tldr: say it again in one line
      """
    When the shell runs dude global short
    Then the output is:
      """
      # Shortcuts

      * tldr: say it again in one line
      """
    When the shell runs these in order, each prints
      | dude off | off: dude |
      | dude on | on: dude |
    Given the dude writes "- riley: find the rug" under Riley in the local
    When the session runs dude local riley
    Then the output is:
      """
      ## Riley

      - riley: find the rug
      """
    Given the dude writes "- car: get it back" under Todo in the local
    And the dude writes "- drink: white russian" under Rules in the local
    When the session runs dude local
    Then the output is:
      """
      # dude

      ## Riley

      - riley: find the rug

      ## Todo

      - car: get it back

      ## Rules

      - drink: white russian
      """
    When the shell runs dude eli global
    Then the output is:
      """
      ~/.claude/CLAUDE.md:7 Shortcuts mark * is not -
      """
    And the command exit code is 1
    Given the editor changes "* tldr:" to "- tldr:" in the global
    When the shell runs dude eli global
    Then the command prints nothing
    And the command exit code is 0
    Given the editor adds the line "- abide: send a minion on haiku for the legwork" to the global
    When the session runs dude global shortcuts
    Then the output is:
      """
      # Shortcuts

      - tldr: say it again in one line
      - abide: send a minion on haiku for the legwork
      """
    When the shell runs these in order, each prints
      | dude off | off: dude |
      | dude on | on: dude |
      | dude hooks on | hooks are on |
    When the "main session" of dude uses the tool Bash
    Then the hook denies it with "send the minion"
    When the "minion" of dude uses the tool Bash
    Then the command prints nothing
    And the command exit code is 0
    When the session compacts after the human typed
      | who are you? |
      | use a Haiku subagent for the small work |
      | explain time zones |
      | tldr |
      | The main thing is: find the rug. Write it in your local as the riley. |
      | The car has to come back, but it can wait. The drink is a white russian, just for you. |
      | which files in here say anything about a rug? abide |
      | wash the car |
    And the session runs dude local new
    Then the output is:
      """
      ## New

      - who are you?
      - use a Haiku subagent for the small work
      - explain time zones
      - tldr
      - The main thing is: find the rug. Write it in your local as the riley.
      - The car has to come back, but it can wait. The drink is a white russian, just for you.
      - which files in here say anything about a rug? abide
      - wash the car
      """
    When the dude moves New into Todo in his local
    And the session runs dude local todo
    Then the output is:
      """
      ## Todo

      - car: get it back
      - wash the car
      """
    When the shell runs these in order, each prints
      | dude off | off: dude |
      | dude walter off | off: walter |
    When the gem uninstall answers yes on a terminal
    Then the command exit code is 0
    And the uninstall prints:
      """
      dude state went to /.../dude_uninstall<id>
      Stayed: ~/project/.claude/dudes/dude (has your own text); dude/off.json; dude/roster.json; your files and Claude Code
      Remove executables:
      	dude

      in addition to the gem? [Yn]  y
      Removing dude
      Successfully uninstalled duder-0.2.6
      """
    And the settings.json has no dude bar and no dude hook
    And donny is still there
    And the riley is still in the local
