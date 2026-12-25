@uninstall
Feature: all the commands run in one home, from gem install to gem uninstall

  @roster:tripped
  Scenario: Each command works after the ones before it
    * > cd ~/project
    * > dude yolo
      """
      """
    * > dude new
      | made: dude |
    * > dude ls
      """
        dude
        donny
      """
    * > dude off
      | off: dude |
    * > dude on
      | on: dude |
    * > dude new walter color blue
      | made: walter |
    * > dude walter mv smokey
      | walter is smokey now |
    * > dude smokey mv walter
      | smokey is walter now |
    * > dude rm
      | removed: dude |
    * > dude -rm
      | back: dude |
    * > dude on
      | dude is on already |
    * > dude bar on
      | bar is on |
    * > dude bar
      | no bar yet for dude |
    * > dude bar brain off
      | brain is off |
    * > dude bar brain on
      | brain is on |
    * > dude bar usage off
      | usage is off |
    * > dude bar usage on
      | usage is on |
    * > dude bar models off
      | models is off |
    * > dude bar off
      | bar is off |
    * > dude bar on
      | bar is on |
    * > dude bar models on
      | models is on |
    * > dude global
      """
      # Core rules

      - run the tests before a commit

      # Shortcuts

      * tldr: say it again in one line
      """
    * > dude global shortcuts
      """
      # Shortcuts

      * tldr: say it again in one line
      """
    * > dude global short
      """
      # Shortcuts

      * tldr: say it again in one line
      """
    * > echo "- abide: send a minion on haiku for the legwork" >> ~/.claude/CLAUDE.md
      """
      """
    * > dude global shortcuts
      """
      # Shortcuts

      * tldr: say it again in one line
      - abide: send a minion on haiku for the legwork
      """
    * > dude off
      | off: dude |
    * > dude on
      | on: dude |
    * > dude eli global
      | ~/.claude/CLAUDE.md:7 Shortcuts mark * is not - |
    * > dude hooks on
      | hooks are on |
