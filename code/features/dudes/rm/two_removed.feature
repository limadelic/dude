@roster:tworemoved
Feature: -rm brings back the last of two removed dudes of one name

  Scenario: -rm takes the last removed dude and leaves the other removed
    * > dude ls
      """
      no dudes yet, start with: dude yolo
      """
    * > dude -rm dude
      """
      back: dude2
      """
    * > dude ls
      """
        1  dude2
      """
    * > jq -r '.dudes|keys[]' ~/.claude/dude/roster.json
      """
      dude1
      dude2
      """
    * > jq -r '.dudes.dude1.removed' ~/.claude/dude/roster.json
      """
      true
      """
    * > jq -r '.dudes.dude1.was' ~/.claude/dude/roster.json
      """
      dude
      """
    * > jq -r '.dudes[].home' ~/.claude/dude/roster.json
      """
      ~/fig/.claude/dudes/dude1
      ~/fig/.claude/dudes/dude2
      """
    * > dude dude1 off
      | dude1 is removed, bring it back with: dude dude1 on |
