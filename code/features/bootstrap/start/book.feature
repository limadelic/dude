Feature: Part 1 of the book, one chapter after another

  @roster:reader
  Scenario: Bootstrap
    * > cd rug
    * > dude yolo
    * > dude new
      | made: dude |
    * > dude ls
      """
        1  dude
      """
    * > dude off
      | off: dude |
    * > dude on
      | on: dude |
    * > dude new walter color blue
      | made: walter |
    * > dude walter off
      | off: walter |
    * > dude walter on
      | on: walter |
    * > dude off walter
      | off: walter |
    * > dude walter mv smokey
      | walter is smokey now |
    * > dude smokey mv walter
      | smokey is walter now |
    * > dude rm
      | removed: dude |
    * > dude -rm
      | back: dude |
    * > dude rm walter
      | removed: walter |
    * > dude walter -rm
      | back: walter |
    * > dude walter rm
      | removed: walter |
    * > dude off
      | off: dude |

  @roster:reader
  Scenario: Bar
    * > dude new
      | made: dude |
    * > dude bar on
      | bar is on |
    * > dude bar
      | no bar yet for dude, it comes after the next turn |
    * > dude bar brain
      | no bar yet for dude, it comes after the next turn |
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

  @roster:ruler
  Scenario: Rules
    * > dude new
      | made: dude |
    * > dude global
      """
      # Core rules

      - run the tests before a commit

      # Shortcuts

      - tldr: say it again in one line
      """
    * > dude global short
      """
      # Shortcuts

      1  tldr: say it again in one line
      """
    * > dude off
      | off: dude |
    * > dude on
      | on: dude |
    * > dude local
      | no local here or above, start one with: dude set KEY WORDS |
    * > dude eli global

  @roster:ruler
  Scenario: Abide
    * > dude new
      | made: dude |
    * > dude off
      | off: dude |
    * > dude on
      | on: dude |
    * > dude hooks on
      | hooks are on |
    * > dude hooks off
      | hooks are off |
