@roster:oldroster
Feature: New writes into the old roster file when only that one is there

  Scenario: A new dude goes into the old roster file
    * > cd ~/fig
    * > dude new robin
      | made: robin |
    * > dude solos
      | wren |
      | robin |
    * > jq -r .dudes.wren.id ~/dude/silos/silo/.claude/skills/silo/silos.json
      | 7f1a2b3c-0601-4000-8000-000000000601 |
    * > jq -r .dudes.wren.emoji ~/dude/silos/silo/.claude/skills/silo/silos.json
      | 🐦 |
    * > jq -r .dudes.wren.type ~/dude/silos/silo/.claude/skills/silo/silos.json
      | solo |
    * > jq -r .dudes.wren.home ~/dude/silos/silo/.claude/skills/silo/silos.json
      | ~/loon/.claude/silos/wren |
    * > jq -r .dudes.robin.id ~/dude/silos/silo/.claude/skills/silo/silos.json
      | 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d |
    * > jq -r .dudes.robin.type ~/dude/silos/silo/.claude/skills/silo/silos.json
      | solo |
    * > jq -r .dudes.robin.home ~/dude/silos/silo/.claude/skills/silo/silos.json
      | ~/fig/.claude/dudes/robin |
    * > jq -r .doms.elm.label ~/dude/silos/silo/.claude/skills/silo/silos.json
      | ~/elm |
    * > jq -r .doms.elm.path ~/dude/silos/silo/.claude/skills/silo/silos.json
      | ~/elm |
    * > ls -A ~/.claude
      """
      jobs
      launches
      projects
      """
