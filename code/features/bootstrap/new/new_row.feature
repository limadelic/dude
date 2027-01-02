@roster:freenewbare
Feature: New writes the row of the dude in the roster

  Scenario: A dude with no dom gets a solo row with its home
    * > cd ~/fig
    * > dude new robin
      | made: robin |
    * > dude solos
      | robin |
    * > jq -r .doms ~/.claude/dude/roster.json
      | {} |
    * > jq -r .dudes.robin.id ~/.claude/dude/roster.json
      | 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d |
    * > jq -r .dudes.robin.type ~/.claude/dude/roster.json
      | solo |
    * > jq -r .dudes.robin.home ~/.claude/dude/roster.json
      | ~/fig/.claude/dudes/robin |
    * > ls ~/fig/.claude/dudes
      | robin |
