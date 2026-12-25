@uninstall @video1
Feature: the script of video 1 runs end to end in one sample home

  Scenario: Video 1 from gem install to gem uninstall
    Given the video 1 project folder
    And the stand-in claude
    And donny was made by hand
    When the gem install runs
    Then the install prints the line "Successfully installed duder-0.2.6"
    When the shell runs dude yolo
    Then the command prints nothing
    And the command exit code is 0
    Given the global CLAUDE.md is:
      """
      # Core rules

      - run the tests before a commit

      # Shortcuts

      - tldr: say it again in one line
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
      | dude rm | removed: dude |
    When the shell runs dude ls
    Then the listing without colours is:
      """
        dude
        donny
      """
    And the name "dude" is struck through
    When the shell runs these in order, each prints
      | dude -rm | back: dude |
      | dude bar on | bar is on |
    When the shell runs dude yolo
    Then claude opened these views
      | agents --dangerously-skip-permissions |
      | agents --dangerously-skip-permissions |
    When the session of dude draws its bar
    And the shell runs dude bar
    Then the output is the bar the session drew
    When the shell runs dude bar brain
    Then the output is only the brain
    When the shell runs these in order, each prints
      | dude bar models off | models is off |
      | dude bar models on | models is on |
    When the shell runs dude global shortcuts
    Then the output is:
      """
      # Shortcuts

      - tldr: say it again in one line
      """
    When the shell runs these in order, each prints
      | dude off | off: dude |
      | dude on | on: dude |
    Given the dude writes his riley in the local
    When the session runs dude local riley
    Then the output is:
      """
      ## Riley

      - riley: find the rug
      """
    Given the editor changes "- tldr:" to "* tldr:" in the global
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
    When the human types "wash the car" and the session compacts
    And the session runs dude local new
    Then the output is:
      """
      ## New

      - wash the car
      """
    When the shell runs these in order, each prints
      | dude off | off: dude |
    When the gem uninstall answers yes on a terminal
    Then the command exit code is 0
    And the uninstall prints:
      """
      dude state went to /.../dude_uninstall<id>
      Stayed: ~/project/.claude/dudes/dude (has your own text); dude/roster.json; dude/off.json; your files and Claude Code
      Remove executables:
      	dude

      in addition to the gem? [Yn]  y
      Removing dude
      Successfully uninstalled duder-0.2.6
      """
    And the settings.json has no dude bar and no dude hook
    And donny is still there
    And the riley is still in the local
